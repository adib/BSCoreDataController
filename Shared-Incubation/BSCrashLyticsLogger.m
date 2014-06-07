//
//  BSCrashLyticsLogger.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 07-06-14.
//  Copyright (c) 2014 Basil Salad Software. All rights reserved.
//

#import <Crashlytics/Crashlytics.h>
#import "BSCrashLyticsLogger.h"

@implementation BSCrashLyticsLogger


- (void)logMessage:(DDLogMessage *)logMessage
{
    NSString    *logMsg     = nil;
    logMsg = logMessage->logMsg;
    
    if (logMsg != nil)
    {
        if (formatter != nil)
        {
            logMsg = [formatter formatLogMessage:logMessage];
        }
        
        CLSLog(@"%@",logMsg);
    }
    return;
}

@end

