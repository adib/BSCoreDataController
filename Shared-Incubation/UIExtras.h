//
//  UIExtras.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 03-07-13.
//
//

#if TARGET_OS_IPHONE
#import <UIKit/UIKit.h>
#else
#import <Cocoa/Cocoa.h>
#endif


@interface NSLayoutConstraint (UIExtras)
+ (id)constraintWithItem:(id)view1 attribute:(NSLayoutAttribute)attr1 relatedBy:(NSLayoutRelation)relation toItem:(id)view2 attribute:(NSLayoutAttribute)attr2 multiplier:(CGFloat)multiplier constant:(CGFloat)c priority:(float) p;
@end


#pragma mark - iOS Section

#if TARGET_OS_IPHONE

@interface UIPopoverController (UIExtras)

-(void) presentPopoverFromSender:(id)sender preferredPresentationDirections:(UIPopoverPreferredPresentationDirection)preferredPresentationDirections;
@end

#endif //TARGET_OS_IPHONE