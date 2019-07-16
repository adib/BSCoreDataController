//
//  BSHumanInterfaceParameter.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 29-06-13.
//
//

#import <Foundation/Foundation.h>
#import "SynthesizeSingleton.h"

@interface BSUserInterfaceDefaults : NSObject
-(id) objectForKeyedSubscript:(NSString*) key;
- (void)setObject:(id)obj forKeyedSubscript:(id<NSCopying>)key;
-(NSDictionary*) layoutMetrics;

@end


DECLARE_SIMPLE_SINGLETON_FOR_CLASS(BSUserInterfaceDefaults)


