declare module "@salesforce/apex/FlightSearchController.searchFlights" {
  export default function searchFlights(param: {sourceIATA: any, destIATA: any, flightDate: any}): Promise<any>;
}
