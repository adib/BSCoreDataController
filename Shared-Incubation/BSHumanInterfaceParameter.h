//
//  BSHumanInterfaceParameter.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 29-06-13.
//
//

#import <Foundation/Foundation.h>
#import "SynthesizeSingleton.h"

@interface BSHumanInterfaceParameter : NSObject
-(id) objectForKeyedSubscript:(NSString*) key;
-(NSMutableDictionary*) layoutMetrics;

@end


DECLARE_SIMPLE_SINGLETON_FOR_CLASS(BSHumanInterfaceParameter)


#if TARGET_OS_IPHONE

@interface UIColor (BSHumanInterfaceParameter)
+(instancetype) colorWithParameterValue:(id) value;
@end

#else // TARGET_OS_IPHONE

@interface NSColor (BSHumanInterfaceParameter)
+(instancetype) colorWithParameterValue:(id) value;
@end

#endif // TARGET_OS_IPHONE
