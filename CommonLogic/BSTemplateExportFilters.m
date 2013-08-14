//
//  BSTemplateExportFilters.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 14-08-13.
//
//

#import "BSTemplateExportFilters.h"
#import "TextUtilities.h"

@implementation BSTemplateExportFilters

- (NSArray *)filters
{
    return @[@"escape_for_html",@"escape_for_csv"];
}


- (NSObject *)filterInvoked:(NSString *)filter withArguments:(NSArray *)args onValue:(NSObject *)value
{
    if ([@"escape_for_html" isEqualToString:filter]) {
        return [[NSString stringWithFormat:@"%@", value] stringByEscapingForHTML];
    } else if([@"escape_for_csv" isEqualToString:filter]) {
        return [[NSString stringWithFormat:@"%@",value] stringByEscapingForCSV];
    }
    return nil;
}

@end
