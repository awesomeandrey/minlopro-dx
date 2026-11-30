@SuppressWarnings('PMD')
public without sharing class TH_CarSaleEvent_ProcessSale extends BasicTriggerHandler {
    private EventBus.TriggerContext ctx {
        get {
            return EventBus.TriggerContext.currentContext();
        }
    }

    private Integer retriesCount {
        get {
            return this.ctx.retries;
        }
    }

    @TestVisible
    private static Integer MAX_RETRIES = 2;

    public override void afterInsert(List<SObject> newRecords) {
        List<CarSaleEvent__e> carSaleEvents = newRecords;
        try {
            if (this.retriesCount == 0) {
                this.handleOriginalBatch(carSaleEvents);
            } else {
                this.handleRetriedBatch(carSaleEvents);
            }
        } catch (DmlException dmlEx) {
            Logger.error('Sending batch for retry due to transient DML exception: {0}', Lists.of(dmlEx.getMessage()));
            throw new EventBus.RetryableException(dmlEx.getMessage());
        } catch (MaximumRetriesExceededException ex) {
            this.sendToDeadLetterQueue(
                carSaleEvents,
                String.format('{0} Last error = {1}', Lists.of(ex.getMessage(), this.ctx.lastError))
            );
        } catch (Exception ex) {
            this.sendToDeadLetterQueue(
                carSaleEvents,
                String.format('Sending events to DLQ for later inspection. Error = {0}', Lists.of(ex.getMessage()))
            );
        }
    }

    private void handleOriginalBatch(List<CarSaleEvent__e> carSaleEvents) {
        Logger.debug('Processing {0} car sale event(s).', Lists.of(carSaleEvents.size().toString()));
        this.logEventsOrder(carSaleEvents);
        Map<String, Car__c> carsByModel = this.selectCarsByModel(carSaleEvents);
        Map<Id, Car__c> carsToUpdate = new Map<Id, Car__c>();
        for (CarSaleEvent__e saleEvent : carSaleEvents) {
            if (!carsByModel.containsKey(saleEvent.Model__c)) {
                throw new UnknownCarModelException(
                    String.format('Unknown car model specified: {0}', Lists.of(saleEvent.Model__c))
                );
            }
            Car__c matchedCar = carsByModel.get(saleEvent.Model__c);
            this.decrementQuantityAvailable(matchedCar, saleEvent.QuantitySold__c);
            carsToUpdate.put(matchedCar.Id, matchedCar);
        }
        Database.update(carsToUpdate.values(), true, AccessLevel.SYSTEM_MODE);
    }

    private void handleRetriedBatch(List<CarSaleEvent__e> carSaleEvents) {
        if (this.retriesCount > MAX_RETRIES) {
            throw new MaximumRetriesExceededException(
                String.format(
                    'Maximum retry attempts exceeded: {0} of {1} attempts.',
                    Lists.of(this.retriesCount.toString(), MAX_RETRIES.toString())
                )
            );
        }
        Logger.debug(
            'Re-processing {0} car sale event(s) | {1} of {2} retries.',
            Lists.of(carSaleEvents.size().toString(), this.retriesCount.toString(), String.valueOf(MAX_RETRIES))
        );
        this.logEventsOrder(carSaleEvents);
        Map<String, Car__c> carsByModel = this.selectCarsByModel(carSaleEvents);
        for (CarSaleEvent__e saleEvent : carSaleEvents) {
            if (!carsByModel.containsKey(saleEvent.Model__c)) {
                throw new UnknownCarModelException(
                    String.format('Unknown car model specified: {0}', Lists.of(saleEvent.Model__c))
                );
            }
            // Deliberately not bulkified - DML runs per event so each one can be checkpointed independently.
            Car__c matchedCar = carsByModel.get(saleEvent.Model__c);
            this.decrementQuantityAvailable(matchedCar, saleEvent.QuantitySold__c);
            Database.update(matchedCar, true, AccessLevel.SYSTEM_MODE);
            // Set checkpoint to resume from in the next batch
            this.ctx.setResumeCheckpoint(saleEvent.ReplayId);
            Logger.debug('Set checkpoint event {0} (model = {1})', Lists.of(saleEvent.ReplayId, saleEvent.Model__c));
        }
    }

    private void decrementQuantityAvailable(Car__c car, Decimal quantitySold) {
        car.QuantityAvailable__c -= quantitySold;
    }

    private Map<String, Car__c> selectCarsByModel(List<CarSaleEvent__e> carSaleEvents) {
        Set<String> models = new Set<String>();
        for (CarSaleEvent__e saleEvent : carSaleEvents) {
            models.add(saleEvent.Model__c);
        }
        Map<String, Car__c> carsByModel = new Map<String, Car__c>();
        for (Car__c car : [SELECT Id, Model__c, QuantityAvailable__c FROM Car__c WHERE Model__c IN :models]) {
            carsByModel.put(car.Model__c, car);
        }
        return carsByModel;
    }

    private void sendToDeadLetterQueue(List<CarSaleEvent__e> carSaleEvents, String errorMessage) {
        Logger.error(errorMessage);
        SystemAlert.Builder alert = new SystemAlert.Builder()
            .withTitle(String.format('Got {0} car sale events in DLQ.', Lists.of(carSaleEvents.size().toString())))
            .withBody(errorMessage)
            .withRecipients(SystemInfoController.getAdminIds())
            .saveAsFile(false);
        SystemAlert.send(alert);
    }

    private void logEventsOrder(List<CarSaleEvent__e> carSaleEvents) {
        List<String> orderedCars = new List<String>();
        for (CarSaleEvent__e evt : carSaleEvents) {
            orderedCars.add(evt.Model__c);
        }
        Logger.debug('Events order: ' + String.join(orderedCars, ' ➡️ '));
    }

    public class UnknownCarModelException extends Exception {
    }

    public class MaximumRetriesExceededException extends Exception {
    }
}
