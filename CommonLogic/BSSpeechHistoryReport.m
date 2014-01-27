//
//  BSSpeechHistoryReport.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 13-08-13.
//
//
#if !TARGET_OS_IPHONE
#import <WebKit/WebKit.h>
#endif
#import <CoreData/CoreData.h>
#import <AddressBook/AddressBook.h>

#import "SpeechTimerConstants.h"
#import "BSSpeechTimerModel.h"
#import "BSSpeechHistoryReport.h"
#import "MGTemplateEngine.h"
#import "BSTemplateExportFilters.h"
#import "ICUTemplateMatcher.h"
#import "BSSpeechLog.h"

@interface BSSpeechHistoryReport()
@property (nonatomic,readonly) NSArray* timerModels;
@end

@implementation BSSpeechHistoryReport


-(id) initWithTimerModels:(NSArray*) timerModels
{
    if ((self = [super init])) {
        _timerModels = timerModels;
    }
    return self;
}


-(void)generate
{
    NSArray* sortedTimerModels = [self.timerModels sortedArrayUsingDescriptors:@[[NSSortDescriptor sortDescriptorWithKey:BSSpeechTimerModelAttributes.startTime ascending:YES]]];
    _timerModels = sortedTimerModels;
    
    MGTemplateEngine* templateEngine = [MGTemplateEngine templateEngine];
    [templateEngine setMatcher:[ICUTemplateMatcher matcherWithTemplateEngine:templateEngine]];
    [templateEngine loadFilter:[BSTemplateExportFilters new]];
    
    NSMutableDictionary* templateVariables = [NSMutableDictionary dictionaryWithCapacity:7];
    [templateVariables setValue:NSLocalizedString(@"Speech History",@"speech history e-mail subject") forKey:@"email_subject"];
    [templateVariables setValue:BSAppMailReferralURLString() forKey:@"app_link"];
    [templateVariables setValue:self.timerModels forKey:@"timerLogs"];
    
#if TARGET_OS_IPHONE
    templateVariables[@"app_platform_designation"] = NSLocalizedString(@"for iOS", @"Speech History Mail");
#else
    templateVariables[@"app_platform_designation"] = NSLocalizedString(@"for OS X", @"Speech History Mail");
#endif

    NSBundle* bundle = [NSBundle mainBundle];
    
    _reportHTML = [templateEngine processTemplateInFileAtPath:[bundle pathForResource:@"HistoryMailTemplate" ofType:@"html"] withVariables:templateVariables];
    
    NSString* csvString = [templateEngine processTemplateInFileAtPath:[bundle pathForResource:@"HistoryMailTemplate" ofType:@"csv"] withVariables:templateVariables];
    _reportCSV = [csvString dataUsingEncoding:NSUTF8StringEncoding];
    
    // generate orator mail
    NSMutableSet* oratorMail = [NSMutableSet setWithCapacity:sortedTimerModels.count];
    for (BSSpeechLog* item in sortedTimerModels) {
        NSSet* mails = item.oratorEmailAddresses;
        if ([mails isKindOfClass:[NSSet class]]) {
            [oratorMail unionSet:mails];
        }
    }
    _mailRecipients = [oratorMail allObjects];
}

#if !TARGET_OS_IPHONE

+(WebPreferences*) defaultWebPreferences
{
    static WebPreferences* obj;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        obj = [[WebPreferences alloc] initWithIdentifier:@"com.basilsalad.BSSpeechHistoryExport"];
        obj.defaultFontSize = 13;
        obj.standardFontFamily = @"HelveticaNeue";
    });
    return obj;
}


+(NSDictionary*) defaultOptionsForHTML
{
    static NSDictionary* options;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        options = @{
                    NSCharacterEncodingDocumentOption : @(NSUTF8StringEncoding),
                    NSWebPreferencesDocumentOption : [self defaultWebPreferences]
                    };
    });
    return options;
}

#endif // !TARGET_OS_IPHONE


#pragma mark Properties

@synthesize timerModels = _timerModels;

@synthesize reportHTML = _reportHTML;

@synthesize reportCSV = _reportCSV;

@synthesize mailRecipients = _mailRecipients;

@end
