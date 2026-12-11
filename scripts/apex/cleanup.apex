// Step 1: Delete Leaf Child Records First
delete [SELECT Id FROM Integration_Log__c LIMIT 10000];
delete [SELECT Id FROM Payment__c LIMIT 10000];
delete [SELECT Id FROM Flight_Booking__c LIMIT 10000];
delete [SELECT Id FROM Loyalty_Member__c LIMIT 10000];

// Step 2: Delete Mid-Level Scheduled Flight Instances
delete [SELECT Id FROM Flight__c LIMIT 10000];

// Step 3: Delete Master Data (Aircraft, Routes, Airports)
delete [SELECT Id FROM Aircraft__c LIMIT 10000];
delete [SELECT Id FROM Route__c LIMIT 10000];
delete [SELECT Id FROM Airport__c LIMIT 10000];

System.debug('>>> All Air India project records successfully deleted.');
