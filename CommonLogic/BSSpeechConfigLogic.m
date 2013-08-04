//
//  BSSpeechConfigLogic.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 04-08-13.
//
//

#import "BSSpeechConfigLogic.h"

@implementation BSSpeechConfigLogic

#pragma mark State Restoration

#if TARGET_OS_IPHONE

- (void)encodeRestorableStateWithCoder:(NSCoder *)coder
{
    // TODO
}

- (void)decodeRestorableStateWithCoder:(NSCoder *)coder
{
    // TODO
}

#endif // TARGET_OS_IPHONE


@end

SYNTHESIZE_SIMPLE_SINGLETON_FOR_CLASS(BSSpeechConfigLogic)
