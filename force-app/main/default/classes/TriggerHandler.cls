public virtual class TriggerHandler {
    private static Set<String> bypassedHandlers = new Set<String>();

    public void run() {
        if (bypassedHandlers.contains(getHandlerName())) {
            return;
        }
        
        if (Trigger.isBefore && Trigger.isInsert) {
            beforeInsert(Trigger.new);
        } else if (Trigger.isBefore && Trigger.isUpdate) {
            beforeUpdate(Trigger.new, Trigger.oldMap);
        } else if (Trigger.isBefore && Trigger.isDelete) {
            beforeDelete(Trigger.old, Trigger.oldMap);
        } else if (Trigger.isAfter && Trigger.isInsert) {
            afterInsert(Trigger.new, Trigger.newMap);
        } else if (Trigger.isAfter && Trigger.isUpdate) {
            afterUpdate(Trigger.new, Trigger.oldMap, Trigger.newMap);
        } else if (Trigger.isAfter && Trigger.isDelete) {
            afterDelete(Trigger.old, Trigger.oldMap);
        } else if (Trigger.isAfter && Trigger.isUndelete) {
            afterUndelete(Trigger.new, Trigger.newMap);
        }
    }

    public static void bypass(String handlerName) { 
        bypassedHandlers.add(handlerName); 
    }
    
    public static void clearBypass(String handlerName) { 
        bypassedHandlers.remove(handlerName); 
    }

    protected virtual void beforeInsert(List<sObject> newList) {}
    protected virtual void beforeUpdate(List<sObject> newList, Map<Id, sObject> oldMap) {}
    protected virtual void beforeDelete(List<sObject> oldList, Map<Id, sObject> oldMap) {}
    protected virtual void afterInsert(List<sObject> newList, Map<Id, sObject> newMap) {}
    protected virtual void afterUpdate(List<sObject> newList, Map<Id, sObject> oldMap, Map<Id, sObject> newMap) {}
    protected virtual void afterDelete(List<sObject> oldList, Map<Id, sObject> oldMap) {}
    protected virtual void afterUndelete(List<sObject> newList, Map<Id, sObject> newMap) {}
    
    private String getHandlerName() {
        return String.valueOf(this).substring(0, String.valueOf(this).indexOf(':'));
    }
}