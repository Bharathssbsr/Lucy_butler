
#If fastq_marker is detected exit the programme
if [[ -f fastq_marker ]]; then
    echo -e "\e[31mfastq_marker exists. Apparently, the fastq files have been already downloaded.\e[0m"
    cat fastq_marker
    exit 0
fi


#Remove the folder if it contains .lock file
find . -type f -name "*.lock" -printf '%h\n' | sort -u | xargs rm -rf
# Read SRA IDs into an array (skip first two lines) and trim spaces
sra_ids=$(tail -n +3 SRA_IDs.txt | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')

# Read fastq filenames without extension into an array
fastq=$(ls *.fastq | sed 's|\.fastq$||')

echo $sra_ids
echo $fastq

# Loop over indices of sra_ids
for i in "${!sra_ids[@]}"; do
  sra="${sra_ids[$i]}"

  # Skip empty lines
  if [[ -z "$sra" ]]; then
    continue
  fi

  # Check if sra exists in fastq array
  if [[ ! " ${fastq[@]} " =~ " ${sra} " ]]; then
    echo "${sra} doesn't exist and downloading"
    #prefetch --progress --verify yes "${sra}" && fasterq-dump --progress "${sra}"
    echo "Moving it into fastq folder"
    mv "${sra}.fastq" fastq
  else
    echo "${sra} was downloaded successfully"
  fi
done

echo -e "\e[34mPrefetch and faster-dump have finished their job\e[0m"

echo -e "\e[35mMoving the FASTQ files into the fastq directory\e[0m"

mkdir -p fastq
mv *.fastq fastq

#creating a marker file to let know that the fastq files have alaredy been downloaded. 
printf "%s\n" fastq/*.fastq > fastq_marker
