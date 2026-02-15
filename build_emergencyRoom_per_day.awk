BEGIN {
    FS = "\t"
#For each respective syndromic file, load in the data, grab the fields that contain the citywide count for all age groups, normalize the date, create an array that contains the count per date and respective syndrome 
    while ((getline line < fileName)>0){
	split (line, fields, FS)
	if (fields[7] == "Date")
	    continue
	if (fields[3] == "Citywide" && fields[6] == "All age groups"){
	    syndrome = fields[2]
	    raw_date = fields[7]
	    count = fields[9] + 0  
	    split(raw_date, parts, "/")
	    month = parts[1]
	    day = parts[2]
	    year = parts[3]

	    year = 2000 + year
	    if (month < 10){
		month = "0" month
	    }
	    if (day < 10){
		day = "0" day
	    }
	
	    new_date = year "-" month "-" day

	    key = new_date "|" syndrome
	    counts[key] = count
	}
    }
    close(fileName)
    exit
}

END{
    #For every value in the array output the date, syndrome, and total count
    n = asorti(counts, sorted) 
    for (i = 1; i <= n; i++){
	split(sorted[i], k, "|")
        date = k[1]
        syndrome = k[2]
	print date "|" syndrome "|" counts[sorted[i]] > newfile
    }
}
