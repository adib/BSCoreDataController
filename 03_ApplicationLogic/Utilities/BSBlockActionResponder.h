//
//  BSBlockActionResponder.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 26/4/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//


#if TARGET_OS_IPHONE
#import <UIKit/UIKit.h>
typedef UIResponder BSResponder;
#else
typedef NSResponder BSResponder;

#endif

NS_ASSUME_NONNULL_BEGIN


@interface BSBlockActionResponder : BSResponder

@end


typedef void (^BSActionHandlerBlock)(id sender);

#if TARGET_OS_IPHONE

@interface UIBarButtonItem (BSBlockActionResponder)

- (instancetype)initWithBarButtonSystemItem:(UIBarButtonSystemItem)systemItem handler:(BSActionHandlerBlock) handler;

@end

#endif

NS_ASSUME_NONNULL_END
