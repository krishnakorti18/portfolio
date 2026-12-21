# Airport Authority Data Analysis

**Tools:** Power BI, Power Query, DAX · **Domain:** Airline Operations

## Objective
Analyse flights by airline, route, cancellation status, delay performance, and passenger feedback.

## Data preparation documented in project notes
- Remove duplicate records, blanks, nulls, and unwanted fields such as `Unnamed: 27`.
- Replace blank cancellation codes with a no-cancellation label.
- Treat missing delay values as zero where the business rule requires it.
- Derive route from origin and destination.
- Set status to Cancelled when the cancellation flag is set; otherwise Delayed when departure delay exceeds 15 minutes; otherwise On Time.
- Link airline lookup data to carrier codes where applicable.

## KPI areas
Total flights, arrivals, departures, delayed flights, cancelled flights, delay percentage, cancellation rate, and average ground time.

## Passenger feedback
Project notes describe airline feedback analysis across cleanliness, staff, food, boarding, baggage, and check-in categories.

## Files still to add
Two PBIX versions and an airline workbook exist in the project file library but are not committed here. Confirm the final PBIX, source, model relationships, and KPI measures before upload. Do not publish restricted operational or passenger data.