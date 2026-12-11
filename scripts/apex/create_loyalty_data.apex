List<Contact> contacts = [SELECT Id FROM Contact WHERE Email IN ('rajesh.kumar@airindia-sample.com', 'priya.sharma@airindia-sample.com', 'ananya.iyer@airindia-sample.com')];
if (!contacts.isEmpty()) {
    delete [SELECT Id FROM Loyalty_Member__c];
    
    List<Loyalty_Member__c> members = new List<Loyalty_Member__c>{
        new Loyalty_Member__c(Passenger__c = contacts[0].Id, Membership_Tier__c = 'Gold', Points__c = 62000, Status__c = 'Active'),
        new Loyalty_Member__c(Passenger__c = contacts[1].Id, Membership_Tier__c = 'Platinum', Points__c = 114000, Status__c = 'Active')
    };
    if (contacts.size() > 2) {
        members.add(new Loyalty_Member__c(Passenger__c = contacts[2].Id, Membership_Tier__c = 'Red (Base)', Points__c = 4500, Status__c = 'Active'));
    }
    insert members;
    System.debug('>>> Loyalty Member records inserted: ' + members.size());
}
