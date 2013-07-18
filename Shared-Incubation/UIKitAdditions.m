//
//  UIKitAdditions.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 18-07-13.
//
//

#import "UIKitAdditions.h"

@implementation UIView (UIKitAdditions)

-(BOOL) recurseSubviewsWithBlock:(BOOL (^)(UIView*)) visitor
{
    if (visitor(self)) {
        for (UIView* subview in self.subviews) {
            if(![subview recurseSubviewsWithBlock:visitor]) {
                return NO;
            }
        }
        return YES;
    }
    return NO;
}

@end