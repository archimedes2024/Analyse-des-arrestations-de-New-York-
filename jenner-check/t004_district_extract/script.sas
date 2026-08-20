/* Adapted from "Analyse des arrestations de New York _SAS.sas" (Questions 6-7).
   Original reads devoir.Adresse (STOP_ID + STOP_LOCATION_FULL_ADDRESS) and
   extracts the borough name that NYPD's own address strings carry in
   trailing parentheses, e.g. "LIVONIA AVENUE && THATFORD AVENUE(BROOKLYN)".
   Here Temp3 is built inline from real address strings sampled from the
   repo's own Adresse.xlsx, and the INDEX/SUBSTRN extraction plus the PROC
   SQL district aggregation are copied unmodified. */

DATA Temp3(KEEP=STOP_ID District);
	LENGTH STOP_LOCATION_FULL_ADDRESS $ 60;
	INPUT STOP_ID STOP_LOCATION_FULL_ADDRESS & $60.;

	* Extraire ce qui se retrouve entre parentheses;
	position_deb = index(STOP_LOCATION_FULL_ADDRESS, "(");
	position_fin = index(STOP_LOCATION_FULL_ADDRESS, ")");
	District = substrn(STOP_LOCATION_FULL_ADDRESS, position_deb+1, position_fin-position_deb -1);
DATALINES;
1 LIVONIA AVENUE && THATFORD AVENUE(BROOKLYN)
2 WASHINGTON AVE && E 171 ST(BRONX)
3 E 170 ST && PARK AVE(BRONX)
4 AVENUE A && E 1 ST(MANHATTAN)
5 AVENUE A && E 1 ST(MANHATTAN)
6 E 234 ST && KATONAH AVE(BRONX)
7 MERMAID AVE && W 32 ST(BROOKLYN)
8 4 W FARMS SQUARE PLZ(BRONX)
9 902 DREW ST(BROOKLYN)
10 STANLEY AVE && PENNSYLVANIA AVE(BROOKLYN)
11 3 AVE && E 165 ST(BRONX)
12 BROADWAY && W 207 ST(MANHATTAN)
13 HYLAN BLVD && GUYON AVE(STATEN ISLAND)
14 JAMAICA AVE && 168 ST(QUEENS)
15 UNION TPKE && QUEENS BLVD(QUEENS)
;
RUN;

PROC CONTENTS data=Temp3;
RUN;

***** Question 7 **************************************************************************************************;

proc sql;
    create table Freq_district as
    select District,
           count(*) as Nombre_dArrestations label="Nombre d'Arrestations",
           (count(*) / (select count(*) from Temp3)) as Pourcentage_au_Total label="Pourcentage au Total" format=percent8.2
    from Temp3
    group by District;
quit;

PROC PRINT DATA=Freq_district;
RUN;
