public with sharing class FlightSearchController {
    @AuraEnabled(cacheable=true)
    public static List<Flight__c> searchFlights(String sourceIATA, String destIATA, Date flightDate) {
        return [
            SELECT Id, Name, Route__r.Route_Name__c, Aircraft__r.Aircraft_Model__c,
                   Departure_Time__c, Arrival_Time__c, Economy_Price__c, Business_Price__c, Available_Seats__c 
            FROM Flight__c 
            WHERE Route__r.Source_Airport__r.Airport_Code__c = :sourceIATA 
            AND Route__r.Destination_Airport__r.Airport_Code__c = :destIATA 
            AND Departure_Date__c = :flightDate 
            AND Flight_Status__c = 'Scheduled' 
            AND Available_Seats__c > 0
            ORDER BY Departure_Time__c ASC
        ];
    }
}