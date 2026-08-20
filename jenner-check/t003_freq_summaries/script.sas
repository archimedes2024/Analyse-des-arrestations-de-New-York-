/* Adapted from "Analyse des arrestations de New York _SAS.sas" (Question 4).
   Original summarizes Temp2 (the recoded subset of devoir.Data) with five
   PROC FREQ/PROC MEANS calls: count of women stopped, arrests by race,
   arrests by month, average stop duration by AM/PM, and CPW-suspicion
   frequency. Here Temp2 is rebuilt inline from the same real NYPD
   stop-and-frisk columns (sampled from the repo's own Data.xlsx) using the
   same recoding logic as the source script's Question 3 step, and the five
   PROC FREQ/PROC MEANS calls below are copied unmodified. */

DATA Temp;
	INPUT STOP_ID STOP_FRISK_DATE STOP_FRISK_TIME STOP_DURATION_MINUTES
		  SUSPECTED_CRIME_DESCRIPTION $ FRISKED_FLAG $ SEARCHED_FLAG $
		  WEAPON_FOUND_FLAG $ SUSPECT_REPORTED_AGE SUSPECT_SEX $
		  SUSPECT_RACE_DESCRIPTION $ 20.;
	FORMAT STOP_FRISK_DATE yymmdd10. STOP_FRISK_TIME time8.;
	DATALINES;
1 22646 31200 4 CPW Y Y Y 21 MALE BLACK
2 22646 12300 1 CPW Y Y Y 25 MALE BLACK
3 22646 1140 1 CPW N Y Y 15 MALE BLACK
4 22646 10800 10 ASSAULT N N N 34 MALE BLACK_HISPANIC
5 22646 10800 10 ASSAULT N N N 28 FEMALE WHITE
6 22646 37800 40 CPW Y N N 30 MALE BLACK
7 22646 43200 8 MENACING N N N 50 FEMALE BLACK
8 22646 4740 1 CPW Y N N 30 MALE WHITE_HISPANIC
9 22646 2340 1 CPW Y N N 18 MALE BLACK
10 22646 12300 1 CPW Y N N 30 FEMALE BLACK
11 22647 16980 2 CPW Y Y Y 27 MALE BLACK_HISPANIC
12 22647 5700 5 CPW N Y Y 23 MALE WHITE_HISPANIC
13 22647 2760 1 CPW Y N N 18 FEMALE BLACK
14 22647 1320 1 CPW Y Y Y 30 MALE BLACK
15 22647 77820 1 CPW Y Y Y 45 MALE BLACK
16 22678 28800 6 CPW Y N N 22 FEMALE WHITE
17 22678 39600 3 ROBBERY N N N 41 FEMALE BLACK
18 22678 50400 12 CPW Y Y N 19 MALE BLACK_HISPANIC
19 22678 61200 2 CPW N N N 65 MALE WHITE
20 22678 72000 7 ASSAULT Y N N 33 FEMALE BLACK
;
RUN;

DATA Temp2(DROP=STOP_FRISK_DATE STOP_FRISK_TIME FRISKED_FLAG SEARCHED_FLAG FRISKED_FLAG
				WEAPON_FOUND_FLAG SUSPECT_REPORTED_AGE);
    SET Temp(RENAME=(SUSPECT_RACE_DESCRIPTION=Race));
	    Mois = MONTH(STOP_FRISK_DATE);
	    Jour = DAY(STOP_FRISK_DATE);
	    Date = STOP_FRISK_DATE;
	    Heure = STOP_FRISK_TIME;
	    FORMAT Date yymmdd10. Heure time8.;

		LENGTH Quart_jour $ 2;
		IF HOUR(STOP_FRISK_TIME) < 12 THEN Quart_jour = 'AM';
	    ELSE Quart_jour = 'PM';

		IF FRISKED_FLAG = 'Y' THEN Frisked = 1;
			ELSE Frisked = 0;
		IF SEARCHED_FLAG = 'Y' THEN Searched = 1;
			ELSE Searched = 0;
		IF FRISKED_FLAG = 'Y' & SEARCHED_FLAG = 'Y' then FS = 1;
			ELSE FS = 0;
		IF WEAPON_FOUND_FLAG = 'Y' THEN Arme = 1;
			ELSE Arme = 0;

	    IF SUSPECT_REPORTED_AGE = . THEN Age_cat = '0';
	    ELSE IF SUSPECT_REPORTED_AGE <= 10 THEN Age_cat = '1';
	    ELSE IF SUSPECT_REPORTED_AGE <= 20 THEN Age_cat = '2';
	    ELSE IF SUSPECT_REPORTED_AGE <= 30 THEN Age_cat = '3';
	    ELSE IF SUSPECT_REPORTED_AGE <= 40 THEN Age_cat = '4';
	    ELSE IF SUSPECT_REPORTED_AGE <= 50 THEN Age_cat = '5';
	    ELSE IF SUSPECT_REPORTED_AGE <= 60 THEN Age_cat = '6';
	    ELSE Age_cat = "7";

    	IF missing(Race) OR Race = '(null)' THEN delete;
		LABEL  Date = "Date de l'arrestation" Race = "Race";

RUN;

***** Question 4 ***********************************************************************************************;

/*i. Le nombre de femmes arretees */
PROC FREQ DATA=Temp2;
TITLE "Le nombre de femmes arretees";
    WHERE SUSPECT_SEX = 'FEMALE';
    TABLES SUSPECT_SEX / nocum nopercent;
RUN;

/*ii. Le nombre d'arrestations par race identifiee*/
PROC FREQ DATA=Temp2;
TITLE "Le nombre d'arrestations par race identifiee";
    TABLES Race / nocum nopercent;
RUN;

/* iii. Le nombre total d'arrestations par mois */
PROC FREQ DATA=Temp2;
TITLE "Le nombre total d'arrestations par mois";
    TABLES Mois / nocum nopercent;
RUN;

/* iv. La duree moyenne d'une arrestation (en minutes) par quart de jour */
PROC MEANS DATA=Temp2 mean;
TITLE "La duree moyenne d'une arrestation (en minutes) par quart de jour";
    CLASS Quart_jour;
    VAR STOP_DURATION_MINUTES;
RUN;

/* v. La frequence des arrestations reliee aux suspicions de detention d'arme (CPW) */
PROC FREQ DATA=Temp2;
TITLE "La frequence des arrestations reliee aux suspicions de detention d'arme (CPW)";
    WHERE SUSPECTED_CRIME_DESCRIPTION = 'CPW';
    TABLES SUSPECTED_CRIME_DESCRIPTION/ nocum nopercent;
RUN;
