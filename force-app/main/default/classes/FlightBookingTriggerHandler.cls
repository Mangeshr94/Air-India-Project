//This apex class is created to handle the trigger events for Flight_Booking__c object. It manages PNR assignment, seat duplication validation, and flight inventory synchronization.
//This is version 1.0 of the FlightBookingTriggerHandler class.
public with sharing class FlightBookingTriggerHandler extends TriggerHandler {
    protected override void beforeInsert(List<sObject> newList) {
        assignPNRNumbers((List<Flight_Booking__c>) newList);
        validateSeatDuplication((List<Flight_Booking__c>) newList, null);
    }

    protected override void beforeUpdate(List<sObject> newList, Map<Id, sObject> oldMap) {
        validateSeatDuplication((List<Flight_Booking__c>) newList, (Map<Id, Flight_Booking__c>) oldMap);
    }

    protected override void afterInsert(List<sObject> newList, Map<Id, sObject> newMap) {
        FlightInventoryService.syncFlightSeatInventory(extractFlightIds((List<Flight_Booking__c>) newList));
    }

    protected override void afterUpdate(List<sObject> newList, Map<Id, sObject> oldMap, Map<Id, sObject> newMap) {
        FlightInventoryService.syncFlightSeatInventory(extractFlightIds((List<Flight_Booking__c>) newList));
    }

    protected override void afterDelete(List<sObject> oldList, Map<Id, sObject> oldMap) {
        FlightInventoryService.syncFlightSeatInventory(extractFlightIds((List<Flight_Booking__c>) oldList));
    }

    private static void assignPNRNumbers(List<Flight_Booking__c> bookings) {
        final String chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
        for (Flight_Booking__c b : bookings) {
            if (String.isBlank(b.PNR_Number__c)) {
                String pnr = '';
                while (pnr.length() < 6) {
                    Integer idx = Math.mod(Math.abs(Crypto.getRandomInteger()), chars.length());
                    pnr += chars.substring(idx, idx + 1);
                }
                b.PNR_Number__c = pnr;
            }
        }
    }

    private static void validateSeatDuplication(List<Flight_Booking__c> bookings, Map<Id, Flight_Booking__c> oldMap) {
        Set<Id> flightIds = new Set<Id>();
        Set<String> requestedSeats = new Set<String>();

        for (Flight_Booking__c b : bookings) {
            if (b.Booking_Status__c == 'Confirmed' && String.isNotBlank(b.Seat_Number__c)) {
                Boolean isNewOrChanged = (oldMap == null) || 
                                         (oldMap.get(b.Id).Seat_Number__c != b.Seat_Number__c) || 
                                         (oldMap.get(b.Id).Booking_Status__c != 'Confirmed');
                if (isNewOrChanged) {
                    flightIds.add(b.Flight__c);
                    requestedSeats.add(b.Seat_Number__c);
                }
            }
        }
        if (flightIds.isEmpty()) return;

        List<Flight_Booking__c> existing = [
            SELECT Id, Flight__c, Seat_Number__c FROM Flight_Booking__c 
            WHERE Flight__c IN :flightIds AND Seat_Number__c IN :requestedSeats AND Booking_Status__c = 'Confirmed'
        ];
        Set<String> occupiedKeys = new Set<String>();
        for (Flight_Booking__c eb : existing) occupiedKeys.add(eb.Flight__c + '_' + eb.Seat_Number__c);

        for (Flight_Booking__c b : bookings) {
            if (occupiedKeys.contains(b.Flight__c + '_' + b.Seat_Number__c)) {
                if (oldMap == null || oldMap.get(b.Id).Seat_Number__c != b.Seat_Number__c) {
                    b.Seat_Number__c.addError('Seat ' + b.Seat_Number__c + ' is already confirmed on this flight.');
                }
            }
        }
    }

    private static Set<Id> extractFlightIds(List<Flight_Booking__c> bookings) {
        Set<Id> ids = new Set<Id>();
        for (Flight_Booking__c b : bookings) {
            if (b.Flight__c != null) ids.add(b.Flight__c);
        }
        return ids;
    }
}