#!/usr/bin/env sh

# Synopsis:
# Run the test runner on a solution.

# Arguments:
# $1: exercise slug
# $2: path to solution folder
# $3: path to output directory

# Output:
# Writes the test results to a results.json file in the passed-in output directory.
# The test results are formatted according to the specifications at https://github.com/exercism/docs/blob/main/building/tooling/test-runners/interface.md

# Example:
# ./bin/run.sh two-fer path/to/solution/folder/ path/to/output/directory/

# If any required arguments is missing, print the usage and exit
if [ -z "$1" ] || [ -z "$2" ] || [ -z "$3" ]; then
    echo "usage: ./bin/run.sh exercise-slug path/to/solution/folder/ path/to/output/directory/"
    exit 1
fi

mkdir -p "$3"
echo "${1}: testing..."

temp_dir=$(mktemp -d)
trap 'rm -rf "${temp_dir}"' EXIT

"${HOME}/.arturo/packages/bin/artcism" "$1" "$2" "${temp_dir}"

if [ -f "${temp_dir}/results.json" ]; then
    # Temporary workaround for Artcism 1.0.0 not trimming whitespace in the message field
    jq '(.message, .tests[]?.message | select(type == "string")) |= trim' "${temp_dir}/results.json" > "${temp_dir}/final-results.json" || exit 1
else
    jq -n '{
        version: 3,
        status: "error",
        message: "The test runner failed to generate your results. Please open a thread on the Exercism forums.",
        tests: []
    }' > "${temp_dir}/final-results.json" || exit 1
fi

cp "${temp_dir}/final-results.json" "${3%/}/results.json"
