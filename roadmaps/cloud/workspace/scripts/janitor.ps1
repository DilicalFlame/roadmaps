#!/usr/bin/env pwsh
# List every resource tagged project=$env:PROJECT_TAG in every region of your cloud.
# This starter only lists; the E-Rank quest "The Janitor" makes it delete.
# The PowerShell twin of janitor.sh.
$ErrorActionPreference = 'Stop'
$tag = if ($env:PROJECT_TAG) { $env:PROJECT_TAG } else { 'bazaar' }
$cloud = if ($env:CLOUD) { $env:CLOUD } else { 'aws' }

function Invoke-Cli {  # run a cloud CLI and stop on failure, like set -e
    $exe, $rest = $args
    & $exe @rest
    if ($LASTEXITCODE) { exit $LASTEXITCODE }
}

switch -Exact ($cloud) {
    'aws' {
        $regions = (Invoke-Cli aws ec2 describe-regions --query 'Regions[].RegionName' --output text) -split '\s+' | Where-Object { $_ }
        foreach ($r in $regions) {
            Invoke-Cli aws resourcegroupstaggingapi get-resources --region $r `
                --tag-filters "Key=project,Values=$tag" `
                --query 'ResourceTagMappingList[].ResourceARN' --output text
        }
    }
    'gcp' { Invoke-Cli gcloud asset search-all-resources --query "labels.project=$tag" '--format=value(name)' }
    'azure' { Invoke-Cli az resource list --tag "project=$tag" --query '[].id' --output tsv }
    default { [Console]::Error.WriteLine('set CLOUD to aws, gcp or azure'); exit 1 }
}
