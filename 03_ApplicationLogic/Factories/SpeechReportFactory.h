//
//  BSSpeechReportFactoryCSV.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 22/4/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import <Foundation/Foundation.h>

#import "BSSpeechHistoryReport.h"

NS_ASSUME_NONNULL_BEGIN

@interface BSSpeechReportFactoryBase : NSObject


@end


@interface BSSpeechReportFactoryCSV: BSSpeechReportFactoryBase<BSSpeechHistoryReportFactory>

@end

@interface BSSpeechReportFactoryHTML: BSSpeechReportFactoryBase<BSSpeechHistoryReportFactory>

#if !TARGET_OS_IPHONE
+(WebPreferences*) defaultWebPreferences;
+(NSDictionary*) defaultOptionsForHTML;
#endif //  !TARGET_OS_IPHONE

@end


@interface BSTemplateValueFilterCSV : NSObject<BSTemplateValueFilter>

@end



@interface BSTemplateValueFilterHTML: NSObject<BSTemplateValueFilter>

@end


@interface BSSpeechReportContextProviderDarwin : NSObject<BSSpeechReportContextProvider>

@end


NS_ASSUME_NONNULL_END
