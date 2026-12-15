@IsTest
private class CarSalePlaygroundControllerTest {
    private static final String WELL_STOCKED_MODEL = 'Toyota Corolla';
    private static final String LOW_STOCK_MODEL = 'Honda Civic';
    private static final Decimal WELL_STOCKED_QTY = 10;
    private static final Decimal LOW_STOCK_QTY = 1;

    @TestSetup
    static void setup() {
        // Platform event trigger handlers (TH_CarSaleEvent_ProcessSale) run as the Automated Process
        // User even when the event was published by this test's own user - Logger needs settings for
        // both contexts to emit during plain Car__c DML (this user) and during event delivery (Automated Process).
        insert new LoggerSettings__c(SetupOwnerId = UserInfo.getUserId(), LogsEmissionDate__c = Date.today());
        insert new LoggerSettings__c(SetupOwnerId = Constants.Users.AutomatedProcessUser.Id, LogsEmissionDate__c = Date.today());
        insert new List<Car__c>{
            new Car__c(Model__c = WELL_STOCKED_MODEL, QuantityAvailable__c = WELL_STOCKED_QTY),
            new Car__c(Model__c = LOW_STOCK_MODEL, QuantityAvailable__c = LOW_STOCK_QTY)
        };
    }

    @IsTest
    static void testGetCars_ReturnsSeededCarsOrderedByQuantityDescending() {
        List<Car__c> cars = CarSalePlaygroundController.getCars();

        Assert.areEqual(2, cars.size(), 'Both seeded cars should be returned.');
        Assert.areEqual(WELL_STOCKED_MODEL, cars[0].Model__c, 'Higher-stock car should be ordered first.');
        Assert.areEqual(LOW_STOCK_MODEL, cars[1].Model__c, 'Lower-stock car should be ordered second.');
    }

    @IsTest
    static void testPublishCarSaleEvents_HappyPath_DecrementsInventory() {
        List<CarSaleEvent__e> events = new List<CarSaleEvent__e>{ buildSaleEvent(WELL_STOCKED_MODEL, 3) };

        Test.startTest();
        CarSalePlaygroundController.publishCarSaleEvents(events);
        Test.getEventBus().deliver();
        Test.stopTest();

        Car__c updatedCar = [SELECT QuantityAvailable__c FROM Car__c WHERE Model__c = :WELL_STOCKED_MODEL];
        Assert.areEqual(
            WELL_STOCKED_QTY - 3,
            updatedCar.QuantityAvailable__c,
            'Quantity Available should be decremented by the Quantity Sold on the first attempt.'
        );
    }

    @IsTest
    static void testUnknownCarModel_SkipsRetryAndGoesStraightToDeadLetterQueue() {
        List<CarSaleEvent__e> events = new List<CarSaleEvent__e>{ buildSaleEvent('Unknown Model XYZ', 1) };

        Test.startTest();
        EventBus.publish(events);
        Test.getEventBus().deliver();
        Test.stopTest();

        Car__c untouchedCar = [SELECT QuantityAvailable__c FROM Car__c WHERE Model__c = :WELL_STOCKED_MODEL];
        Assert.areEqual(
            WELL_STOCKED_QTY,
            untouchedCar.QuantityAvailable__c,
            'An unknown model should never touch any Car__c inventory.'
        );
        LogData logData = new LogData(Logger.currentEvent());
        Assert.areEqual(LoggingLevel.ERROR, logData.level, 'Dead-letter routing should log at ERROR level.');
        Assert.areEqual(
            TH_CarSaleEvent_ProcessSale.class.getName(),
            logData.stackTrace.className,
            'The dead-letter log should originate from the platform event trigger handler.'
        );
        Assert.areEqual(
            Constants.Users.AutomatedProcessUser.Id,
            logData.authorId,
            'The dead-letter log should be emitted by the Automated Process user that processes the platform event.'
        );
    }

    @IsTest
    static void testOversell_DmlExceptionBecomesRetryableException() {
        List<CarSaleEvent__e> events = new List<CarSaleEvent__e>{ buildSaleEvent(LOW_STOCK_MODEL, LOW_STOCK_QTY + 10) };

        Test.startTest();
        EventBus.publish(events);
        Test.getEventBus().deliver();
        Test.stopTest();

        Car__c unchangedCar = [SELECT QuantityAvailable__c FROM Car__c WHERE Model__c = :LOW_STOCK_MODEL];
        Assert.areEqual(
            LOW_STOCK_QTY,
            unchangedCar.QuantityAvailable__c,
            'An oversell should roll back entirely, not partially apply.'
        );
        LogData logData = new LogData(Logger.currentEvent());
        Assert.areEqual(LoggingLevel.ERROR, logData.level, 'A retried DML failure should log at ERROR level.');
        Assert.areEqual(
            TH_CarSaleEvent_ProcessSale.class.getName(),
            logData.stackTrace.className,
            'The retry log should originate from the platform event trigger handler.'
        );
        Assert.areEqual(
            Constants.Users.AutomatedProcessUser.Id,
            logData.authorId,
            'The retry log should be emitted by the Automated Process user that processes the platform event.'
        );
    }

    @IsTest
    static void testMaxRetriesExceeded_SendsToDeadLetterQueue() {
        List<CarSaleEvent__e> events = new List<CarSaleEvent__e>{ buildSaleEvent(LOW_STOCK_MODEL, LOW_STOCK_QTY + 10) };

        Test.startTest();
        EventBus.publish(events);
        Test.getEventBus().deliver(); // Attempt 1 - retries 0 - handleOriginalBatch;
        Test.getEventBus().deliver(); // Attempt 2 - retries 1 - handleRetriedBatch;
        Test.getEventBus().deliver(); // Attempt 3 - retries 2 - handleRetriedBatch;
        Test.getEventBus().deliver(); // Attempt 4 - retries 3 - exceeds MAX_RETRIES, gives up;
        Test.stopTest();

        Car__c unchangedCar = [SELECT QuantityAvailable__c FROM Car__c WHERE Model__c = :LOW_STOCK_MODEL];
        Assert.areEqual(
            LOW_STOCK_QTY,
            unchangedCar.QuantityAvailable__c,
            'An oversell should never apply, even after retries are exhausted.'
        );
        LogData logData = new LogData(Logger.currentEvent());
        Assert.areEqual(
            LoggingLevel.ERROR,
            logData.level,
            'Exhausting retries should route the batch to the dead-letter queue at ERROR level.'
        );
        Assert.areEqual(
            TH_CarSaleEvent_ProcessSale.class.getName(),
            logData.stackTrace.className,
            'The dead-letter log should originate from the platform event trigger handler.'
        );
        Assert.areEqual(
            Constants.Users.AutomatedProcessUser.Id,
            logData.authorId,
            'The dead-letter log should be emitted by the Automated Process user that processes the platform event.'
        );
    }

    @IsTest
    static void testCarUpdate_LogsInventoryChange() {
        Car__c car = [SELECT Id, QuantityAvailable__c FROM Car__c WHERE Model__c = :WELL_STOCKED_MODEL];

        Test.startTest();
        car.QuantityAvailable__c = car.QuantityAvailable__c - 1;
        update car;
        Test.stopTest();

        LogData logData = new LogData(Logger.currentEvent());
        Assert.areEqual(
            TH_Car_LogInventoryChanges.class.getName(),
            logData.stackTrace.className,
            'The inventory-change log should originate from the Car__c trigger handler.'
        );
        Assert.areEqual(
            UserInfo.getUserId(),
            logData.authorId,
            'The inventory-change log should be emitted by the user performing the update.'
        );
    }

    @IsTest
    static void testPublishCarSaleEvents_NullInput_ThrowsAuraHandledException() {
        Boolean exceptionThrown = false;

        try {
            CarSalePlaygroundController.publishCarSaleEvents(null);
        } catch (AuraHandledException ahe) {
            exceptionThrown = true;
        }

        Assert.isTrue(exceptionThrown, 'A null events list should surface as an AuraHandledException, not leak internals.');
    }

    private static CarSaleEvent__e buildSaleEvent(String model, Decimal quantitySold) {
        return new CarSaleEvent__e(Model__c = model, QuantitySold__c = quantitySold);
    }
}
