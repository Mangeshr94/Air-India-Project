public with sharing class FlightInventoryService {
    public static void syncFlightSeatInventory(Set<Id> flightIds) {
        if (flightIds == null || flightIds.isEmpty()) return;

        List<AggregateResult> aggResults = [
            SELECT Flight__c flightId, COUNT(Id) totalBooked 
            FROM Flight_Booking__c 
            WHERE Flight__c IN :flightIds AND Booking_Status__c = 'Confirmed' 
            GROUP BY Flight__c
        ];

        Map<Id, Integer> flightBookedMap = new Map<Id, Integer>();
        for (AggregateResult ar : aggResults) {
            flightBookedMap.put((Id) ar.get('flightId'), (Integer) ar.get('totalBooked'));
        }

        List<Flight__c> flightsToUpdate = new List<Flight__c>();
        for (Id fId : flightIds) {
            Integer booked = flightBookedMap.containsKey(fId) ? flightBookedMap.get(fId) : 0;
            flightsToUpdate.add(new Flight__c(Id = fId, Booked_Seats_Count__c = booked));
        }

        if (!flightsToUpdate.isEmpty()) {
            Database.update(flightsToUpdate, false);
        }
    }
}