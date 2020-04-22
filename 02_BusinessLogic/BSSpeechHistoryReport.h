//
//  BSSpeechHistoryReport.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 13-08-13.
//
//

#import <Foundation/Foundation.h>

#import "BSSpeechTimeEntity.h"

@class WebPreferences;
@class BSSpeechHistoryReport;
// ---

@protocol BSTemplateGenerator<NSObject>
-(NSData*) processTemplateInFile:(NSURL*) file withVariables:(NSDictionary<NSString*,id>*) variables;
@end

@protocol BSTemplateFileProvider<NSObject>
-(NSURL*) HTMLTemplateFile;
-(NSURL*) CSVTemplateFile;
@end


@protocol BSSpeechHistoryReportFactory <NSObject>

-(BSSpeechHistoryReport*) newSpeechHistoryReportWithSpeechTimes:(NSArray<id<BSSpeechTimeEntity>>*) models;

@end


@interface BSSpeechHistoryReport : NSObject


-(id) initWithTimerModels:(NSArray*) timerModels;

-(void) generate;

@property (nonatomic,readonly) NSString* reportHTML;

@property (nonatomic,readonly) NSData* reportCSV;

@property (nonatomic,readonly) NSArray* mailRecipients;

#if !TARGET_OS_IPHONE
+(WebPreferences*) defaultWebPreferences;
+(NSDictionary*) defaultOptionsForHTML;
#endif //  !TARGET_OS_IPHONE
@end



