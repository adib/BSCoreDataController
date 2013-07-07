#!/bin/sh

#  update_mo.sh
#  Resonate
#  Updates Core Data generated classes - requires mogenerator
# 
#  Created by Sasmito Adibowo on 28-11-11.
#  Copyright (c) 2011 Basil Salad Software. All rights reserved.

baseClass=KSExtensibleManagedObject


function update_model()
{

    fileDir=`dirname "${1}"`
    curVer=`/usr/libexec/PlistBuddy "${1}/.xccurrentversion" -c 'print _XCCurrentVersionName'`
    
    echo mogenerator  --model "${1}/$curVer" --output-dir "${fileDir}/" --base-class $baseClass  --template-var arc=true
    mogenerator  --model "${1}/$curVer" --output-dir "${fileDir}/" --base-class $baseClass  --template-var arc=true

}

DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
echo $DIR

find "$DIR/.." -iname \*.xcdatamodeld -print0 | while read -d $'\0' i; do update_model "$i"; done
