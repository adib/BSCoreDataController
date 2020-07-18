//
//  BSLineNumberLogFormatter.m
//  Scuttlebutt
//
//  Created by Sasmito Adibowo on 23-05-14.
//  Copyright (c) 2014 Basil Salad Software. All rights reserved.
//

#import <CocoaLumberjack/CocoaLumberjack.h>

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
    //NSString *path = [NSString stringWithCString:logMessage->_file encoding:NSASCIIStringEncoding];
    NSString* path = logMessage->_file;
    NSString *fileName = [path lastPathComponent];
    return [NSString stringWithFormat:@"%@\t%@:%lu\t%@", [_dateFormatter stringFromDate:logMessage->_timestamp], fileName, (unsigned long)logMessage->_line, logMessage->_message];
}
@end
