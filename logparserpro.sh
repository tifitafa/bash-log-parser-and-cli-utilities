#!/bin/bash


# Setup Variables 
TIME_STAMP=$(date +%Y_%m_%d_%H_%M_%S_)
ZIP_WANTED=0
MODE="default"
ARG1=""
ARG2=""

# Prompting code
# ask the user for the Web source file
if [ -z "$1" ]; then
     # Use read -p to ask the user for the file name
    read -p "Please enter the name of the source web log file: " INPUT_FILE
else
    INPUT_FILE="$1"
    # Shift so we can still handle flags like -s, -d, -z
    shift
fi

# Argument handling
# check to see if we are in default mode or Pro mode
if [[ "$1" != -* ]] && [ "$#" -eq 1 ]; then
    OUTPUT_FILE="$1"
else
    # Loop to handle the -s, -d, and -z flags
    while [ "$#" -gt 0 ]; do
        case "$1" in
            -s)
                MODE="single"
                ARG1="$2"
                FILE_INFO="s-$ARG1"
                shift 2
                ;;
            -d)
                MODE="double"
                ARG1=$(echo "$2" | cut -d',' -f1)
                ARG2=$(echo "$2" | cut -d',' -f2)
                FILE_INFO="d-$ARG1-$ARG2"
                shift 2
                ;;
            -z)
                ZIP_WANTED=1
                shift
                ;;
            *)
                echo "Error: Unknown flag $1"
                exit 1
                ;;
        esac
    done
    OUTPUT_FILE="results_${TIME_STAMP}${FILE_INFO}.csv"
fi

# Validation Rules 
# Checking if the file (either from arg or prompt) actually exists
if [ ! -f "$INPUT_FILE" ]; then
    echo "Error: Input file '$INPUT_FILE' not found."
    exit 2
fi

# Rule check: -z cannot be used alone
if [ "$ZIP_WANTED" -eq 1 ] && [ "$MODE" == "default" ]; then
    echo "Error: You must use -s or -d if you want to use -z."
    exit 3
fi

# Main 
echo "Processing..."

# awk for column cleanup and filtering 
awk -F, -v m="$MODE" -v t1="$ARG1" -v t2="$ARG2" '
BEGIN { 
    OFS=","; 
    #  6-column header 
    print "IP,Date,Method,URL,Protocol,Status";
}
{
    split($2, d_parts, ":");
    clean_date = substr(d_parts[1], 2);
    split($3, r_parts, " ");
    line = $1 "," clean_date "," r_parts[1] "," r_parts[2] "," r_parts[3] "," $4;

    # Pattern matching filters
    if (m == "single") {
        if (line ~ t1) { print line; count++; }
    } else if (m == "double") {
        if (line ~ t1 && line ~ t2) { print line; count++; }
    } else {
        print line;
        count++;
    }
}
END {
    print count > ".count_log"
}' "$INPUT_FILE" > "$OUTPUT_FILE"

# Show matches in terminal
MATCHES=$(cat .count_log)
rm .count_log
echo "$MATCHES records processed."

#  Zip code
if [ "$ZIP_WANTED" -eq 1 ]; then
    ZIP_NAME="${OUTPUT_FILE%.csv}.zip"
    zip -q "$ZIP_NAME" "$OUTPUT_FILE" #
    echo "Compressed results into: $ZIP_NAME"
fi

exit 0