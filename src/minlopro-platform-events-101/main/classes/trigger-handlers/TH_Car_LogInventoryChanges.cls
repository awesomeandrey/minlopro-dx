public inherited sharing class TH_Car_LogInventoryChanges extends BasicTriggerHandler {
    public override void afterUpdate(Map<Id, SObject> oldMap, Map<Id, SObject> newMap) {
        List<String> orderedCars = new List<String>();
        for (Car__c orderedCarRecord : (List<Car__c>) Trigger.new)
            orderedCars.add(orderedCarRecord.Model__c);
        Logger.debug('Records order: ' + String.join(orderedCars, ' ➡️ '));

        for (Car__c orderedCarRecord : (List<Car__c>) Trigger.new) {
            Car__c oldCar = (Car__c) oldMap.get(orderedCarRecord.Id);
            Car__c newCar = (Car__c) newMap.get(orderedCarRecord.Id);
            if (oldCar.QuantityAvailable__c != newCar.QuantityAvailable__c) {
                Logger.debug(
                    'Car__c {0} ({1}) QuantityAvailable__c changed from {2} to {3}.',
                    new List<Object>{
                        orderedCarRecord.Id,
                        newCar.Model__c,
                        oldCar.QuantityAvailable__c,
                        newCar.QuantityAvailable__c
                    }
                );
            }
        }
    }
}
