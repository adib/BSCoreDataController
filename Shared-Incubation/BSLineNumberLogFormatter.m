//
//  BSLineNumberLogFormatter.m
//  Scuttlebutt
//
//  Created by Sasmito Adibowo on 23-05-14.
//  Copyright (c) 2014 Basil Salad Software. All rights reserved.
//

#import "BSLineNumberLogFormatter.h"

@implementation BSLineNumberLogFormatter {
    NSDateFormatter* _dateFormatter;
}

-(instancetype) init
{
    if (self = [super init]) {
        _dateFormatter = [NSDateFormatter new];
        _dateFormatter.formatterBehavior = NSDateFormatterBehavior10_4;
        _dateFormatter.dateFormat = @"yyyy-MM-dd HH:mm:ss:SSS Z";
    }
    return self;
}

- (NSString *)formatLogMessage:(DDLogMessage *)logMessage
{
    NSString *path = [NSString stringWithCString:logMessage->file encoding:NSASCIIStringEncoding];
    NSString *fileName = [path lastPathComponent];
    return [NSString stringWithFormat:@"%@\t%@:%d\t%@", [_dateFormatter stringFromDate:logMessage->timestamp], fileName, logMessage->lineNumber, logMessage->logMsg];
}
@end
