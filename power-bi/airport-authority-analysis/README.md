# Airport Authority Data Analysis

**Domain:** Airline Operations · **Tools:** Power BI, Power Query, DAX

## Objective
Analyse flights by airline, route, cancellation status, delay performance, and passenger feedback.

## Data preparation documented in project notes
- Remove duplicate records and clean blanks, nulls, and unwanted fields such as `Unnamed: 27`.
- Replace blank cancellation codes with a no-cancellation label.
- Treat missing delay values as zero where the business rule requires it.
- Derive route from origin and destination.
- Set status to Cancelled when the cancellation flag is set; otherwise Delayed when departure delay exceeds 15 minutes; otherwise On Time.
- Link airline lookup data to carrier codes where applicable.

## KPI areas
Total flights, arrivals, departures, delayed flights, cancelled flights, delay percentage, cancellation rate, and average ground time.

## Passenger feedback
Project notes describe airline feedback analysis across cleanliness, staff, food, boarding, baggage, and check-in categories.

## Files and validation
Two PBIX versions and an airline workbook exist in the file library but are not committed here. Confirm the final PBIX, source, model relationships, and KPI measures before upload. Reconcile status counts to the source and do not publish restricted operational or passenger data.
