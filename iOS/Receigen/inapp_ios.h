Receigen: version 4.1.2


Basic options 
-l --language <value>               The target language. Either 'ObjC' or 'Swift'. 
-o --os <value>                     The target operating system. Either 'OSX' or 'iOS'. 
-i --identifier <value>             The bundle identifier 
-v --version <value>                The bundle version 
-p --prefix <value>                 The code prefix 
-s --success <value>                The success behavior. Possible values are 'DoNothing', 'RunApplication', 'CheckInApp', 'CheckInAppAndReceipt', 'CallBlock', 'CallFunction'. 
-f --failure <value>                The failure behavior. Possible values are 'DoNothing', 'ExitWith173', 'RefreshReceipt', 'CallBlock', 'CallFunction', 'DoCrash'. 

Advanced options 
   --openssl-version <value>        The base version of OpenSSL to use. Possible values are '1.0', '1.1'. 
-r --receipt-path <value>           The path to the receipt 
   --function-name <value>          The name of the validation function 
   --check-signature                If passed, check the bundle signature 
   --check-entitlements             If passed, check the bundle entitlements 
   --receipt-identifier <value>     The receipt identifier if different from the bundle identifier 
   --receipt-version <value>        The receipt version if different from the bundle version 
   --loose-receipt-identifier-check If passed, loosely check the receipt identifier 
   --loose-receipt-version-check    If passed, loosely check the receipt version 
   --root-ca-content <value>        The root certificate in PEM-encoded format 
   --root-ca-name <value>           The root certificate signer name 
   --root-ca-fingerprint <value>    The root certificate signer SHA-1 fingerprint (40 hexadecimal characters) 
   --signer-oid <value>             The signing certificate signer OID 

Experimental options 
   --block-types <value>            The code block types to include as comma separated values. Possible values are 'GetMainBundle', 'LoadReceipt', 'GetGUID', 'CheckBundleSignature', 'CheckBundleEntitlements', 'CheckBundleIdentifier', 'CheckBundleVersion', 'GetReceiptInformation', 'CheckReceiptSignature', 'CheckReceiptIdentifier', 'CheckReceiptVersion', 'CheckReceiptExpirationDate', 'CheckReceiptHash', 'AppRunner', 'InAppChecker', 'Misc', 'CleanUp', 'EntryPoint'. 
   --dont-obfuscate                 Generate code without obfuscation 

Miscellaneous 
-h --help                           Display this help and exit 

