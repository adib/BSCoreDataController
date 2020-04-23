//
//  BSSpeechReportFactoryCSV.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 22/4/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//


#if !TARGET_OS_IPHONE
#import <sys/sysctl.h>
#import <WebKit/WebKit.h>
#else
#import <UIKit/UIKit.h>
#endif

#import "SpeechReportFactory.h"

#import "SpeechTimerConstants.h"

#import "BSTemplateProcessorMG.h"


@interface BSSpeechReportFactoryBase()

@property (nonatomic, readonly) NSURL* templateFile;

@property (nonatomic, readonly) id<BSTemplateValueFilter> valueFilter;

- (BSSpeechHistoryReport *)newReportWithEntries:(NSArray<id<BSSpeechLogEntry>> *)entries;

@end


@interface BSSpeechReportFactoryCSV()

@end

@interface BSSpeechReportFactoryHTML()

@end



@implementation BSSpeechReportFactoryBase

- (BSSpeechHistoryReport *)newReportWithEntries:(NSArray<id<BSSpeechLogEntry>> *)entries
{
    id<BSSpeechReportContextProvider> contextProvider = [BSSpeechReportContextProviderDarwin new];
    id<BSTemplateProcessor> templateProcessor = [BSTemplateProcessorMG new];
    
    BSSpeechHistoryReport* report = [[BSSpeechHistoryReport alloc] initWithTimerModels:entries  templateProcessor:templateProcessor contextProvider:contextProvider filter:self.valueFilter templateFile:self.templateFile];
    return report;
}

@dynamic valueFilter;

@dynamic templateFile;

@end


@implementation BSSpeechReportFactoryCSV

@synthesize valueFilter = _valueFilter;

-(id<BSTemplateValueFilter>)valueFilter
{
    if(!_valueFilter) {
        _valueFilter = [BSTemplateValueFilterCSV new];
    }
    return _valueFilter;
}

@synthesize templateFile = _templateFile;

-(NSURL *)templateFile
{
    if(!_templateFile) {
        NSBundle* bundle = [NSBundle bundleForClass:[self class]];
        _templateFile = [bundle URLForResource:@"HistoryMailTemplate" withExtension:@"csv"];
    }
    return _templateFile;
}

@end


@implementation BSSpeechReportFactoryHTML

@synthesize valueFilter = _valueFilter;

-(id<BSTemplateValueFilter>)valueFilter
{
    if(!_valueFilter) {
        _valueFilter = [BSTemplateValueFilterHTML new];
    }
    return _valueFilter;
}

@synthesize templateFile = _templateFile;

-(NSURL *)templateFile
{
    if(!_templateFile) {
        NSBundle* bundle = [NSBundle bundleForClass:[self class]];
        _templateFile = [bundle URLForResource:@"HistoryMailTemplate" withExtension:@"html"];
    }
    return _templateFile;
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

@end


@implementation BSSpeechReportContextProviderDarwin

-(NSString*) appReferralHyperlink
{
    return BSAppMailReferralURLString();
}

-(NSString*) appFullNameText
{
    #if !TARGET_OS_IPHONE
    NSString* systemName = @"macOS";
    #else
    NSString* systemName = [[UIDevice currentDevice] systemName];
    #endif
    return [NSString localizedStringWithFormat:NSLocalizedString(@"Speech Timer for %@", @"App Full Name"), systemName];
}

-(NSString*) emailSubject
{
    return NSLocalizedString(@"Speech History",@"speech history e-mail subject");
}

@end


@implementation BSTemplateValueFilterCSV

- (NSString *)filterValue:(NSString *)value
{
    return [value stringByReplacingOccurrencesOfString:@"\"" withString:@"\"\""];
}

@end


@implementation BSTemplateValueFilterHTML

- (NSString *)filterValue:(NSString *)value
{
    return [[[value stringByReplacingOccurrencesOfString:@"&" withString:@"&#38;"]
             stringByReplacingOccurrencesOfString:@"<" withString:@"&#60;"]
            stringByReplacingOccurrencesOfString:@">" withString:@"&#62;"];
}

@end
