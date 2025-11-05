

#!/bin/bash
# =====================================================================
# Script: combine.sh
# Purpose: Merge all Terraform configuration and variable files into one file
# Project: EKS Cluster Deployment on AWS
# Author: Binank (auto-updated by ChatGPT)
# =====================================================================

OUTPUT_FILE="combined.tf"

# Clear any existing combined file
> "$OUTPUT_FILE"

echo "🚀 Starting Terraform file merge..."
echo "============================================"

# Find and sort all Terraform-related files (.tf and .tfvars)
FILES=$(find . -maxdepth 1 -type f \( -name "*.tf" -o -name "*.tfvars" \) | sort)

# Loop through and append each file
for file in $FILES; do
  if [[ "$file" == "./$OUTPUT_FILE" ]]; then
    continue  # Skip the combined file itself
  fi

  echo "✅ Adding: ${file#./}"
  {
    echo -e "\n\n# ======= Start of ${file#./} =======\n"
    cat "$file"
    echo -e "\n# ======= End of ${file#./} =======\n"
  } >> "$OUTPUT_FILE"
done

echo "============================================"
echo "🎉 Merge completed successfully!"
echo "📄 Combined file created: $OUTPUT_FILE"
echo "💡 Tip: Run 'terraform fmt $OUTPUT_FILE' to format the final output"

