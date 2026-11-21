#!/bin/sh
# List every resource tagged project=$PROJECT_TAG in every region of your cloud.
# This starter only lists; the E-Rank quest "The Janitor" makes it delete.
set -eu
tag=${PROJECT_TAG:-bazaar}
case "${CLOUD:-aws}" in
  aws)
    for r in $(aws ec2 describe-regions --query 'Regions[].RegionName' --output text); do
      aws resourcegroupstaggingapi get-resources --region "$r" \
        --tag-filters "Key=project,Values=$tag" \
        --query 'ResourceTagMappingList[].ResourceARN' --output text
    done ;;
  gcp)
    gcloud asset search-all-resources --query "labels.project=$tag" --format='value(name)' ;;
  azure)
    az resource list --tag "project=$tag" --query '[].id' --output tsv ;;
  *)
    echo "set CLOUD to aws, gcp or azure" >&2; exit 1 ;;
esac
