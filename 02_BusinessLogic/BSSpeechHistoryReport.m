//
//  BSSpeechHistoryReport.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 13-08-13.
//
//
#import "BSSpeechTimeEntity.h"

#import "SpeechTimerConstants.h"
#import "BSSpeechHistoryReport.h"
#import "BSTimeIntervalFormatter.h"

@interface BSSpeechHistoryReport()
@property (nonatomic,readonly) NSArray<id<BSSpeechLogEntry>>* timerModels;

@property (nonatomic, readonly) id<BSTemplateProcessor> templateProcessor;

@property (nonatomic, readonly) id<BSSpeechReportContextProvider> contextProvider;
@property (nonatomic, readonly) id<BSTemplateValueFilter> filter;

@property (nonatomic, readonly) BSTimeIntervalFormatter* timeIntervalFormatter;

@property (nonatomic, readonly) NSURL* templateFile;

@end


@implementation BSSpeechHistoryReport


-(id) initWithTimerModels:(NSArray*) timerModels
{
    if ((self = [super init])) {
        _timerModels = timerModels;
    }
    return self;
}


-(instancetype) initWithTimerModels:(NSArray<id<BSSpeechLogEntry>>*) timerModels
templateProcessor:(id<BSTemplateProcessor>) templateProcessor
  contextProvider:(id<BSSpeechReportContextProvider>) contextProvider
           filter:(id<BSTemplateValueFilter>) filter
     templateFile:(NSURL*) templateFile
{
    if ((self = [super init])) {
        _timerModels = timerModels;
        _templateProcessor = templateProcessor;
        _contextProvider = contextProvider;
        _templateFile = templateFile;
        _filter = filter;
    }
    return self;
}




-(void)generate
{
    NSArray<id<BSSpeechLogEntry>>* sortedTimerModels = [self.timerModels sortedArrayUsingComparator:^NSComparisonResult(id<BSSpeechLogEntry> _Nonnull obj1, id<BSSpeechLogEntry>  _Nonnull obj2) {
        return [obj1.startTime compare:obj2.startTime];
    }];
    id<BSTemplateProcessor> templateEngine = self.templateProcessor;
    id<BSSpeechReportContextProvider> contextProvider = self.contextProvider;
    id<BSTemplateValueFilter> filter = self.filter;
    BSTimeIntervalFormatter* timeFormatter = self.timeIntervalFormatter;

    NSMutableDictionary* templateVariables = [NSMutableDictionary dictionaryWithCapacity:7];
    [templateVariables setValue:contextProvider.emailSubject forKey:@"email_subject"];
    [templateVariables setValue:contextProvider.appReferralHyperlink forKey:@"app_link"];
    
    NSMutableArray* timerLogs = [NSMutableArray arrayWithCapacity:[sortedTimerModels count]];
    
    NSString* (^formatTimeInterval)(NSTimeInterval interval) = ^NSString*(NSTimeInterval interval) {
        NSString* formatted = [timeFormatter stringFromTimeInterval:interval];
        NSString* filtered = [filter filterValue:formatted];
        return filtered != nil ? filtered : @"";
    };
    
    NSString* (^formatTimeMarkLabel)(BSSpeechTimeMark timeMark) = ^NSString*(BSSpeechTimeMark timeMark) {
        switch (timeMark) {
            case BSSpeechTimeMarkNone:
            case BSSpeechTimeMarkStarted:
                return NSLocalizedString(@"Undertimed",@"Time Mark");
            case BSSpeechTimeMarkGreen:
                return NSLocalizedString(@"Green",@"Time Mark");
            case BSSpeechTimeMarkYellow:
                return NSLocalizedString(@"Yellow", @"Time Mark");
            case BSSpeechTimeMarkRed:
                return NSLocalizedString(@"Red",@"Time Mark");
            case BSSpeechTimeMarkBlink:
                return NSLocalizedString(@"Blink", @"Time Mark");
            case BSSpeechTimeMarkStop:
                return NSLocalizedString(@"Stop", @"Time Mark");
        }
        return @"(time mark)";
    };
    
    NSString* (^emitString)(NSString* source) = ^NSString*(NSString* source) {
        NSString* f = [filter filterValue:source];
        return f != nil ? f : @"";
    };
    
    NSFormatter* timestampFormatter = ^NSFormatter*(){
        // ISO 8601 date format is not recognized by Excel nor numbers. Just use a plain one.
        NSDateFormatter* df = [NSDateFormatter new];
        df.dateFormat = @"dd-MMM-yyyy HH:mm:ss";
        return df;
    }();
    
    [sortedTimerModels enumerateObjectsUsingBlock:^(id<BSSpeechLogEntry>  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        NSString* startTimeShortDateLabel = @"";
        NSString* startTimeShortTimeLabel = @"";
        NSDate* startTime = obj.startTime;
        if(startTime) {
            startTimeShortDateLabel = [[[self class] shortDateFormatter] stringFromDate:startTime];
            startTimeShortTimeLabel = [[[self class] shortTimeFormatter] stringFromDate:startTime];
        }

        NSDictionary* entry = @{
            @"startTime": emitString([timestampFormatter stringForObjectValue:obj.startTime]),
            @"startTimeShortDateLabel" : emitString(startTimeShortDateLabel),
            @"startTimeShortTimeLabel": emitString(startTimeShortTimeLabel),
            @"oratorName": emitString(obj.oratorName),
            @"speechTypeName": emitString(obj.speechTypeName),
            @"currentTimeLabel": formatTimeInterval(obj.currentTime),
            @"currentTimeMarkLabel": formatTimeMarkLabel(obj.currentTimeMark),
            @"timeMarkGreenLabel": formatTimeInterval(obj.timeMarkGreenValue),
            @"timeMarkYellowLabel": formatTimeInterval(obj.timeMarkYellowValue),
            @"timeMarkRedLabel": formatTimeInterval(obj.timeMarkRedValue),
            @"timeMarkBlinkLabel": formatTimeInterval(obj.timeMarkBlinkValue),
            @"timeMarkStopLabel": formatTimeInterval(obj.timeMarkStopValue),
        };
        [timerLogs addObject:entry];
    }];
    
    [templateVariables setValue:timerLogs forKey:@"timerLogs"];

#if TARGET_OS_IPHONE
    templateVariables[@"app_platform_designation"] = NSLocalizedString(@"for iOS", @"Speech History Mail");
#else
    templateVariables[@"app_platform_designation"] = NSLocalizedString(@"for OS X", @"Speech History Mail");
#endif

    _reportText = [templateEngine processTemplateInFile:self.templateFile withVariables:templateVariables];

    // generate orator mail
    NSMutableSet* oratorMail = [NSMutableSet setWithCapacity:sortedTimerModels.count];
    [sortedTimerModels enumerateObjectsUsingBlock:^(id<BSSpeechLogEntry>  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        NSSet* mails = obj.oratorEmailAddressSet;
        if(mails) {
            [oratorMail unionSet:mails];
        }
    }];
    _mailRecipients = [oratorMail allObjects];
}



#pragma mark Properties

@synthesize timerModels = _timerModels;

@synthesize mailRecipients = _mailRecipients;

@synthesize templateProcessor = _templateProcessor;

@synthesize contextProvider = _contextProvider;

@synthesize templateFile = _templateFile;

@synthesize filter = _filter;

@synthesize timeIntervalFormatter = _timeIntervalFormatter;

-(BSTimeIntervalFormatter *)timeIntervalFormatter
{
    if(!_timeIntervalFormatter) {
        _timeIntervalFormatter = [BSTimeIntervalFormatter new];
    }
    return _timeIntervalFormatter;
}

#pragma mark Class Methods


+(NSDateFormatter*) shortDateFormatter
{
    static NSDateFormatter* fmt;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        fmt = [NSDateFormatter new];
        fmt.dateStyle = NSDateFormatterShortStyle;
        fmt.timeStyle = NSDateFormatterNoStyle;
    });
    return fmt;
}

+(NSDateFormatter*) shortTimeFormatter
{
    static NSDateFormatter* fmt;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        fmt = [NSDateFormatter new];
        fmt.dateStyle = NSDateFormatterNoStyle;
        fmt.timeStyle = NSDateFormatterShortStyle;
    });
    return fmt;
}


@end



