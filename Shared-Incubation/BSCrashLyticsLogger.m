//
//  BSCrashLyticsLogger.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 07-06-14.
//  Copyright (c) 2014 Basil Salad Software. All rights reserved.
//

#import <Crashlytics/Crashlytics.h>
//#import <Fabric/Fabric.h>
#import "BSCrashLyticsLogger.h"

@implementation BSCrashLyticsLogger


- (void)logMessage:(DDLogMessage *)logMessage
{
    NSString    *logMsg     = nil;
    logMsg = logMessage->_message;
    
    if (logMsg != nil)
    {
        id <DDLogFormatter> formatter = _logFormatter;
        if (formatter != nil)
        {
            logMsg = [formatter formatLogMessage:logMessage];
        }
        
        CLS_LOG(@"%@",logMsg);
    }
    return;
}

@end

