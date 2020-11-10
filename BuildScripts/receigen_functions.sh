#!/bin/bash
# Functions for calling receigen in the build script

# expected input variables
#  RECEIGEN_OUTPUT_DIR
#  VERSION_KEY
#  OS_TYPE

# Receigen binary
RECEIGEN="/Applications/Receigen.app/Contents/MacOS/Receigen"

# Extract Info.plist information
#IDENTIFIER=`/usr/libexec/PlistBuddy -c "Print CFBundleIdentifier" "$INFOPLIST_FILE"`
IDENTIFIER="${PRODUCT_BUNDLE_IDENTIFIER}"
#VERSION=$(echo $(/usr/libexec/PlistBuddy -c "Print ${VERSION_KEY}" "$INFOPLIST_FILE"))
if [[ "${PLATFORM_NAME}" == "iphoneos" ]]; then
    VERSION_KEY="CFBundleVersion"
    VERSION=$(echo $(/usr/libexec/PlistBuddy -c "Print ${VERSION_KEY}" "$INFOPLIST_FILE"))
else
    VERSION="${MARKETING_VERSION}"
    VERSION_KEY="CFBundleVersion"
fi

# Check if the generation is needed
function check_generate()
{
    local RECEIGEN_PREFIX="$1"
    local RECEIGEN_SUCCESS="$2"
    local RECEIGEN_FAIL="$3"
    local HEADER="$4"
    if [ -e "$HEADER" ]; then
        IDENTIFIER_MATCH=`egrep -q  "Bundle Identifier\\s*\\:\\s*$IDENTIFIER" "$HEADER" && echo "1"`
        VERSION_MATCH=`egrep -q "Bundle Version\\s*\\:\\s*$VERSION" "$HEADER" && echo "1"`
        PARAMETERS_MATCH="$IDENTIFIER_MATCH$VERSION_MATCH"
        echo "Identifier match: ${IDENTIFIER_MATCH} version match: ${VERSION_MATCH}"
        if [ "x$PARAMETERS_MATCH" = "x11" ]; then
            SKIP="YES"
        fi
    fi
    
    # Generate the header file if needed
    if [ "x$SKIP" = "x" ]; then
        $RECEIGEN   --openssl-version 1.1  --os "$OS_TYPE" --prefix "$RECEIGEN_PREFIX" --success "$RECEIGEN_SUCCESS" --failure "$RECEIGEN_FAIL" --identifier $IDENTIFIER --version $VERSION > "$HEADER"
    fi
}
