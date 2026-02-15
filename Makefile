#Build all the generated outputs
all: scatterPlot.pdf ten_lowest_epi_days.txt

#Build total EMS counts per day and ratio of non-life-threatening calls to total calls from the raw EMS data using two text files that will flag the EMS code as life-threatening or non-life-threatening
total_ems_daily.txt: EMS_Incident_Dispatch_Data_20241110.tsv.gz ems_non_life_threatening_codes.txt ems_life_threatening_codes.txt build_total_ems_daily.awk
	gawk -f build_total_ems_daily.awk

#Build citywide total EPI counts per day for each condition from raw EPI data
epi_asthma_citywide_daily.txt: epi_asthma_daily_utf8.csv build_emergencyRoom_per_day.awk
	gawk -v fileName=epi_asthma_daily_utf8.csv -v newfile=epi_asthma_citywide_daily.txt -f build_emergencyRoom_per_day.awk

epi_diarrhea_citywide_daily.txt: epi_diarrhea_daily_utf8.csv build_emergencyRoom_per_day.awk
	gawk -v fileName=epi_diarrhea_daily_utf8.csv -v newfile=epi_diarrhea_citywide_daily.txt -f build_emergencyRoom_per_day.awk

epi_influenzaLike_citywide_daily.txt: epi_influenzaLike_daily_utf8.csv build_emergencyRoom_per_day.awk
	gawk -v fileName=epi_influenzaLike_daily_utf8.csv -v newfile=epi_influenzaLike_citywide_daily.txt -f build_emergencyRoom_per_day.awk

epi_respiratory_citywide_daily.txt: epi_respiratory_daily_utf8.csv build_emergencyRoom_per_day.awk
	gawk -v fileName=epi_respiratory_daily_utf8.csv -v newfile=epi_respiratory_citywide_daily.txt -f build_emergencyRoom_per_day.awk

epi_vomiting_citywide_daily.txt: epi_vomiting_daily_utf8.csv build_emergencyRoom_per_day.awk
	gawk -v fileName=epi_vomiting_daily_utf8.csv -v newfile=epi_vomiting_citywide_daily.txt -f build_emergencyRoom_per_day.awk

#Build total EPI counts per day and ratio of non-life-threatening visits to total visits by aggregating all the daily counts from each condition, using the condition as an identifer if it is life-threatening or non-life-threatening
total_epi_daily.txt: epi_asthma_citywide_daily.txt epi_diarrhea_citywide_daily.txt epi_influenzaLike_citywide_daily.txt epi_respiratory_citywide_daily.txt epi_vomiting_citywide_daily.txt build_total_epi_daily.awk
	gawk -f build_total_epi_daily.awk epi_asthma_citywide_daily.txt epi_diarrhea_citywide_daily.txt epi_influenzaLike_citywide_daily.txt epi_respiratory_citywide_daily.txt epi_vomiting_citywide_daily.txt

#Flag major sporting events and combine the EMS and EPI ratios from the day before, during, and after the event
sports_ems_epi_compound_daily.txt: sports_views_data.txt total_ems_daily.txt total_epi_daily.txt build_sports_dates_ratios.awk
	gawk -f build_sports_dates_ratios.awk > sports_ems_epi_compound_daily.txt

#Create a scatter plot mapping the combined EMS and EPI ratios vs the sports viewership and a text file that contains the 10 lowest EPI days
scatterPlot.pdf ten_lowest_epi_days.txt: sports_ems_epi_compound_daily.txt scatterPlot.py
	python3 scatterPlot.py > ten_lowest_epi_days.txt

#Delete all generated files and plots
clean:
	rm total_ems_daily.txt epi_asthma_citywide_daily.txt epi_diarrhea_citywide_daily.txt epi_influenzaLike_citywide_daily.txt epi_respiratory_citywide_daily.txt epi_vomiting_citywide_daily.txt total_epi_daily.txt sports_ems_epi_compound_daily.txt scatterPlot.pdf ten_lowest_epi_days.txt
