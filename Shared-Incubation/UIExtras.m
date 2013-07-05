//
//  UIExtras.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 03-07-13.
//
//

#import "UIExtras.h"



@implementation NSLayoutConstraint (UIExtras)

+ (id)constraintWithItem:(id)view1 attribute:(NSLayoutAttribute)attr1 relatedBy:(NSLayoutRelation)relation toItem:(id)view2 attribute:(NSLayoutAttribute)attr2 multiplier:(CGFloat)multiplier constant:(CGFloat)c priority:(float) p
{
    NSLayoutConstraint* constraint = [self constraintWithItem:view1 attribute:attr1 relatedBy:relation toItem:view2 attribute:attr2 multiplier:multiplier constant:c];
    constraint.priority = p;
    return constraint;
}


@end

#pragma mark - iOS Section

#if TARGET_OS_IPHONE

@implementation UIPopoverController (UIExtras)

-(void) presentPopoverFromSender:(id)sender preferredPresentationDirections:(UIPopoverPreferredPresentationDirection)preferredPresentationDirections;
{
    CGRect rect = CGRectZero;
    if ([sender isKindOfClass:[UIButton class]]) {
        rect = [[(UIButton*) sender titleLabel] frame];
    } else if([sender isKindOfClass:[UIView class]]) {
        rect = [(UIView*) sender bounds];
    }
    [self presentPopoverFromRect:rect inView:sender preferredPresentationDirections:UIPopoverPreferredPresentationDirectionAbove];
}

@end

#endif //TARGET_OS_IPHONE