//
//  BSSpeechHistoryReport.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 13-08-13.
//
//

#import <Foundation/Foundation.h>

#import "BSSpeechLogEntry.h"

@class WebPreferences;
@class BSSpeechHistoryReport;
// ---

@protocol BSTemplateProcessor
-(NSString*) processTemplateInFile:(NSURL*) file withVariables:(NSDictionary<NSString*,id>*) variables;
@end


@protocol BSSpeechReportContextProvider

-(NSString*) appReferralHyperlink;
-(NSString*) appFullNameText;
-(NSString*) emailSubject;


@end


@protocol BSSpeechHistoryReportFactory

-(BSSpeechHistoryReport*) newReportWithEntries:(NSArray<id<BSSpeechLogEntry>>*) entries;

@end


@protocol BSTemplateValueFilter


-(NSString*) filterValue:(NSString*) value;

@end


@interface BSSpeechHistoryReport : NSObject

-(instancetype) initWithTimerModels:(NSArray<id<BSSpeechLogEntry>>*) timerModels
                  templateProcessor:(id<BSTemplateProcessor>) templateProcessor
                    contextProvider:(id<BSSpeechReportContextProvider>) contextProvider
                             filter:(id<BSTemplateValueFilter>) filter
                       templateFile:(NSURL*) templateFile;


//-(instancetype) initWithTimerModels:(NSArray*) timerModels;

-(void) generate;

//@property (nonatomic,readonly) NSString* reportHTML;

//@property (nonatomic,readonly) NSData* reportCSV;

@property (nonatomic, readonly) NSString* reportText;

@property (nonatomic,readonly) NSArray* mailRecipients;


@end

