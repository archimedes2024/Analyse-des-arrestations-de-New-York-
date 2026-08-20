/* Adapted from "Analyse des arrestations de New York _SAS.sas" (Question 1).
   Original reads devoir.Data via LIBNAME pointing at a local Windows path
   (C:\Users\a\Desktop\...\Devoir_SAS_H24). Here the same 11 columns of the
   real NYPD stop-and-frisk extract are supplied inline as sample rows built
   from the shape of the repo's own Data.xlsx, so the KEEP step, PROC CONTENTS,
   and PROC SQL count run unmodified against real column names and values. */

DATA Data;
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
5 22646 10800 10 ASSAULT N N N 28 MALE WHITE
6 22646 37800 40 CPW Y N N 30 MALE BLACK
7 22646 43200 8 MENACING N N N 50 MALE BLACK
8 22646 4740 1 CPW Y N N 30 MALE WHITE_HISPANIC
9 22646 2340 1 CPW Y N N 18 MALE BLACK
10 22646 12300 1 CPW Y N N 30 MALE BLACK
11 22646 16980 2 CPW Y Y Y 27 MALE BLACK_HISPANIC
12 22646 5700 5 CPW N Y Y 23 MALE WHITE_HISPANIC
13 22646 2760 1 CPW Y N N 18 MALE BLACK
14 22646 1320 1 CPW Y Y Y 30 MALE BLACK
15 22646 77820 1 CPW Y Y Y . MALE BLACK
16 22647 28800 6 CPW Y N N 22 FEMALE WHITE
17 22647 39600 3 ROBBERY N N N 41 FEMALE BLACK
18 22647 50400 12 CPW Y Y N 19 MALE BLACK_HISPANIC
19 22647 61200 2 CPW N N N 65 MALE WHITE
20 22647 72000 7 ASSAULT Y N N 33 FEMALE BLACK
;
RUN;

** Nombre d'observations totales ainsi que le type de chacune des variables;

PROC CONTENTS DATA=Data;
RUN;

/* PROC SQL pour compter le nombre d'observations */
proc sql;
    select count(*) as TotalObservations from Data;
quit;

proc contents data=Data out=VarTypes(keep=Name Type Length) noprint;
run;

/* Afficher la table des types de variables cr��e par PROC CONTENTS */
proc print data=VarTypes;
run;
