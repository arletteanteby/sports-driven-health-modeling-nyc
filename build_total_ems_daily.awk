BEGIN{
    FS= "\t"
#create two arrays with the non-life threatening and life threatening codes (there are some codes that are for testing or other non-health related calls)     
    while ((getline code < "ems_non_life_threatening_codes.txt") > 0){
	nonlife_threat[code] = 1
    }
    close("ems_non_life_threatening_codes.txt")

    while ((getline code < "ems_life_threatening_codes.txt") > 0){
        life_threat[code] = 1
    }
    close("ems_life_threatening_codes.txt")
    
#load in all the EMS data, normalize the date, and create two arrays one with the total non-life threatening counts per day and another with the life threatening counts 
    file = "zcat EMS_Incident_Dispatch_Data_20241110.tsv.gz"
    
    while((file | getline line)>0){
	split(line,fields,FS)
	if (fields[1] == "CAD_INCIDENT_ID")
	    continue
	split(substr(fields[2],1,10), parts, "/")
	d = parts[3] "-" parts[1] "-" parts[2]
	final_call_type = fields[5]
	if (final_call_type in nonlife_threat){
	    nonlife_threat_counts[d]++
	}else if (final_call_type in life_threat){
	    life_threat_counts[d]++
	}
    }
    close(file)
    exit 
}

END{
    #loop through each day to print the total non-life threatening, life threatening and ratio of the two counts per day 
    t = asorti(nonlife_threat_counts, sorted_days)
    for (i = 1; i<=t; i++){
	day = sorted_days[i]
	nl_threat = nonlife_threat_counts[day]
	l_threat = life_threat_counts[day]
	total = nl_threat + l_threat
	if (total > 0 ){
	    ratio= nl_threat / total
	    print day "|" nl_threat "|" l_threat "|" ratio > "total_ems_daily.txt"
	}
    }
}
