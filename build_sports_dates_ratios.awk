BEGIN {
    FS = "|"
#Load in the file that contains the dates of major sports events as well as their respective viewership and create a sports_dates array that contains the event and viewership # for each sports date
    while ((getline line < "sports_views_data.txt") > 0){
	split(line, fields, FS)
	date = fields[1]
	views = fields [2]
	event = fields[3]
	
	sports_dates[date] = views "|" event
    }
    close("sports_views_data.txt")
#Load in the file that contains the aggregated ems counts per day as well as the ratio of non-life-threatening/total and create an ems_dates array that contains the respective ratio for each date     
    while ((getline line < "total_ems_daily.txt") > 0){
        split(line, fields, FS)
        date = fields[1]
        ems_ratio = fields [4]

        ems_dates[date] = ems_ratio
    }
    close("total_ems_daily.txt")
#Load in the file that contains the aggregated epi counts per day as well as the ratio of non-life-threatening/total and create an epi_dates array that contains the respective ratio for each date  
    while ((getline line < "total_epi_daily.txt") > 0){
        split(line, fields, FS)
        date = fields[1]
        epi_ratio = fields [4]

        epi_dates[date] = epi_ratio
    }
    close("total_epi_daily.txt")
    exit
}
END{
    #For each sorted sports date, create an average of the ems/epi ratio of the previous and following date(to establish a baseline), then create a compound ems/epi ratio that contains the ems/epi ratio on that respective date divided by the ems/epi average
    #Output the normalized date, the ems compound, the epi compound, the views, and the sports event 
    n = asorti(sports_dates,sorted_dates)
    
    for (i = 1; i <= n; i++){
	date = sorted_dates[i]
	split(sports_dates[date], views_and_event, "|")
	views = views_and_event[1]
	event = views_and_event[2]
	
	split(date, d, "-")
	ts = mktime(d[1] " " d[2] " " d[3] " 00 00 00") # https://www.gnu.org/software/gawk/manual/html_node/Time-Functions

	prev_date = strftime("%Y-%m-%d", ts - 86400)
	next_date = strftime("%Y-%m-%d", ts + 86400)

	if (!(date in ems_dates) || !(date in epi_dates))
	    continue
        if (!(prev_date in ems_dates) || !(next_date in ems_dates))
	    continue
	if (!(prev_date in epi_dates) || !(next_date in epi_dates))
	    continue

	ems_average =(ems_dates[prev_date] + ems_dates[next_date])/2
	epi_average =(epi_dates[prev_date] + epi_dates[next_date])/2
	
	ems_compound = (ems_dates[date])/ems_average
	epi_compound = (epi_dates[date])/epi_average

	print date "|" ems_compound "|" epi_compound "|" views "|" event 
    }
}
