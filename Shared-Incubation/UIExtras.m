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

@implementation UIViewController (UIExtras)

-(BOOL) isLandscape
{
//    CGRect bounds = CGRectZero;
//    UIWindow* window = self.view.window;
//    if (window) {
//        bounds = [window bounds];
//    } else {
//        bounds = [[UIScreen mainScreen] bounds];
//    }
//    if (!CGRectIsEmpty(bounds)) {
//        return bounds.size.width > bounds.size.height;
//    }
    CGRect bounds = self.view.bounds;
    return bounds.size.width > bounds.size.height;
}

@end

#endif //TARGET_OS_IPHONE


@implementation NSCoder (UIExtras)

#if TARGET_OS_IPHONE

-(void) encodeButtonTitle:(UIButton*) button forKey:(NSString*) key
{
    if(!button) {
        return;
    }
    NSMutableDictionary* titles = [NSMutableDictionary new];
    void(^encodeState)(UIControlState state) = ^(UIControlState state) {
        NSAttributedString* attributedString = [button attributedTitleForState:state];
        if (attributedString) {
            titles[@(state)] = attributedString;
        } else {
            NSString* str = [button titleForState:state];
            if (str) {
                titles[@(state)] = str;
            }
        }
    };
    
    encodeState(UIControlStateNormal);
    encodeState(UIControlStateHighlighted);
    encodeState(UIControlStateDisabled);
    encodeState(UIControlStateSelected);
    NSDictionary* dict = @{
                           @"titles":titles,
                           @"numberOfLines" : @(button.titleLabel.numberOfLines)
                           };
    [self encodeObject:dict forKey:key];
}


-(void) decodeButtonTitle:(UIButton*) button forKey:(NSString*) key
{
    if(!button) {
        return;
    }
    NSDictionary* dict = [self decodeObjectForKey:key];
    if ([dict isKindOfClass:[NSDictionary class]]) {
        button.titleLabel.numberOfLines = [dict[@"numberOfLines"] integerValue];

        NSDictionary* titles = dict[@"titles"];
        if ([titles isKindOfClass:[NSDictionary class]]) {
            void(^decodeState)(UIControlState state) = ^(UIControlState state) {
                id obj = titles[@(state)];
                if ([obj isKindOfClass:[NSAttributedString class]]) {
                    [button setAttributedTitle:obj forState:state];
                } else if([obj isKindOfClass:[NSString class]]) {
                    [button setTitle:obj forState:state];
                }
            };
            decodeState(UIControlStateSelected);
            decodeState(UIControlStateHighlighted);
            decodeState(UIControlStateDisabled);
            decodeState(UIControlStateNormal);
        }
    }
}
#endif


@end
