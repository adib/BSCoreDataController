//
//  TimeIntervalView.h
//  Sandbox
//
//  Created by Sasmito Adibowo on 11/01/2009.
//  Copyright 2009 Arcle Technologies. All rights reserved.
//

#if TARGET_OS_IPHONE
#import <UIKit/UIKit.h>
#else
#import <Cocoa/Cocoa.h>
#endif


@interface BSTimeIntervalView :
#if TARGET_OS_IPHONE
    UIView
#else
    NSView
#endif


@property (nonatomic) NSTimeInterval displayedTime;
@property (nonatomic,strong) NSString* timeSeparator;
@property (nonatomic) BOOL separatorDisplayed;
#if TARGET_OS_IPHONE
@property (nonatomic,strong) UIFont* displayFont;
@property (nonatomic, strong) UIColor *backgroundColor;
@property (nonatomic, strong) UIColor *textColor;
#else
@property (nonatomic,strong) NSFont* displayFont;
@property (nonatomic, strong) NSColor *backgroundColor;
@property (nonatomic, strong) NSColor *textColor;

#endif

@property (nonatomic) CGFloat horizontalInsetRatio;


@end
