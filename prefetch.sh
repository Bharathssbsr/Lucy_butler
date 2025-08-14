#!/bin/bash

echo "Initiating prefetch"

# Remove all .lock directories
echo "Removing all .lock directories..."
find . -type f -name "*.lock" -printf '%h\n' | sort -u | xargs -r rm -rf
echo "Removing folders with tmp"
find . -type f -name "*.tmp" -printf '%h\n' | sort -u | xargs -r rm -rf



#Execute if fastq_marker file doest execute. Marker file verification file that indicates job has been done. 

if [[ ! -f fastq_marker ]];then
   echo "Initiating sra file downloads"
   # Loop over SRR IDs in file (skip header lines if any) using a for loop instead of while
   for srr in $(tail -n +3 SRA_IDs.txt); do    
       # If the correspodning fastq file alraedy exists;there is no point in redownlaoding
       if [[ ! -f "$srr.fastq" ]]; then
           echo "Downloading $srr"
           prefetch --verify yes --progress "$srr" 
       else
           echo "$srr.fastq already exists"
       fi
   done

else
     echo -e "\e[31mApparently all the fastq files were downloaded. Therefore, terminating the prefetch..\e[0m"
     echo "fastq folder"
     cat fastq_marker	

fi



