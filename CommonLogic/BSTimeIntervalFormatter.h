//
//  BSTimeIntervalFormatter.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 15-09-13.
//
//

#import <Foundation/Foundation.h>

#import "FoundationAdditions.h"

@interface BSTimeIntervalFormatter : NSFormatter

- (NSString *)stringFromTimeInterval:(NSTimeInterval)ti;

@end


DECLARE_SIMPLE_SINGLETON_FOR_CLASS(BSTimeIntervalFormatter)