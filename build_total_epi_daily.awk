BEGIN{
    FS = "|"
}
#For each syndromic file containing the date, syndrome, and total count, aggregate Asthma, Respiratory,and Influenza-like illness counts to compute the total non-life-threatening count per day, aggregate all other syndromes to compute the life-threatening count per day, and maintain an array of total counts per day

{
    date = $1
    syndrome  = $2
    count = $3 + 0

	if (syndrome == "Asthma" || syndrome == "Respiratory" || syndrome == "Influenza-like illness (ILI)"){
	    non_life_threat[date] += count
	}else{
	    life_threat[date] += count
	}
       total[date] += count
    close(file_name)
}

END{
    #Loop through each sorted date and output the normalized date, non-life-threatening count, life-threatening count, and ratio for each day
    n = asorti(total, total_sorted)
    for (i = 1; i <= n; i++) {
        day = total_sorted[i]
        nl = non_life_threat[day]
        l  = life_threat[day]
        t  = total[day]
	ratio = nl/t

        print day "|" nl "|" l "|" ratio > "total_epi_daily.txt"
    }
}
