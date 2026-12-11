import { LightningElement, track } from 'lwc';
import searchFlights from '@salesforce/apex/FlightSearchController.searchFlights';

export default class FlightSearchWizard extends LightningElement {
    @track sourceAirport = '';
    @track destinationAirport = '';
    @track travelDate = '';
    @track flights = [];

    handleSourceChange(event) { this.sourceAirport = event.target.value.toUpperCase(); }
    handleDestChange(event) { this.destinationAirport = event.target.value.toUpperCase(); }
    handleDateChange(event) { this.travelDate = event.target.value; }

    async handleSearch() {
        if (!this.sourceAirport || !this.destinationAirport || !this.travelDate) return;
        try {
            this.flights = await searchFlights({
                sourceIATA: this.sourceAirport,
                destIATA: this.destinationAirport,
                flightDate: this.travelDate
            });
        } catch (error) {
            console.error('Error fetching flights', error);
        }
    }
}