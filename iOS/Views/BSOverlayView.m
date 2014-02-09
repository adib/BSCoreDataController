//
//  BSOverlayView.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 05-01-14.
//  Copyright (c) 2014 Basil Salad Software. All rights reserved.
//
#import "FoundationAdditions.h"
#import "BSUserInterfaceDefaults.h"
#import "BSOverlayView.h"
#import "UIImage+ImageEffects.h"

/*
 Options for future development:
 - Use a toolbar's layer to get the frosted glass effect on a view - https://github.com/JagCesar/iOS-blur
 - Use Core Image & GLKit to render the frosted glass - https://github.com/carlos4242/FrostedGlass
 */
@interface BSOverlayView ()

@property (nonatomic,readonly) UIImage* backgroundImage;

@end

@implementation BSOverlayView

- (id)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        // Initialization code
        self.contentMode = UIViewContentModeRedraw;
    }
    return self;
}


- (void)drawRect:(CGRect)dirtyRect
{
    if (self.hidden) {
        // updating may require updating the background frost image, which is expensive.
        return;
    }
    // clipping the image to the dirty rect may not be a good idea because we're going to convolve the image and subdividing it may create convolution artifacts.
    UIView* backgroundView = self.backgroundView;
    CGRect backgroundViewBounds = backgroundView.bounds;
    CGContextRef context;
    
    CGPoint offset = [self convertPoint:backgroundViewBounds.origin fromView:backgroundView];
    context = UIGraphicsGetCurrentContext();
    CGContextSaveGState(context);
    CGContextTranslateCTM(context, offset.x, offset.y);
    [self.backgroundImage drawInRect:backgroundViewBounds blendMode:kCGBlendModeCopy alpha:1];
    CGContextRestoreGState(context);
}


-(void)setCenter:(CGPoint)center
{
    [super setCenter:center];
    [self setNeedsDisplay];
}


-(void) recacheBackgroundView
{
    _backgroundImage = nil;
    [self setNeedsDisplay];
}

#pragma mark Property Access

@synthesize backgroundImage = _backgroundImage;

-(UIImage *)backgroundImage
{
    if (!_backgroundImage) {
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
        UIView* backgroundView = self.backgroundView;
        CGRect backgroundViewBounds = backgroundView.bounds;
        UIGraphicsBeginImageContextWithOptions(backgroundViewBounds.size, YES, 0);
        // not much point in setting afterScreenUpdates to YES since it only captures screen updates after animation.
        [backgroundView drawViewHierarchyInRect:backgroundViewBounds afterScreenUpdates:NO];
        UIImage* backgroundImage = UIGraphicsGetImageFromCurrentImageContext();
        UIColor* backgroundColor = self.backgroundColor;
        if (backgroundColor) {
            float alpha = [params[@"timerFlagAlphaValue"] floatValue];
            UIColor* tint = [backgroundColor colorWithAlphaComponent:alpha];
            backgroundImage = [backgroundImage applyBlurWithRadius:[params[@"flagBlurRadius"] floatValue] tintColor:tint saturationDeltaFactor:1.8f maskImage:nil];
        } else {
            backgroundImage = [backgroundImage applyLightEffect];
        }
        UIGraphicsEndImageContext();
        _backgroundImage = backgroundImage;
    }
    return _backgroundImage;
}

-(void)setBackgroundColor:(UIColor *)backgroundColor
{
    [super setBackgroundColor:backgroundColor];
    _backgroundImage = nil;
    [self setNeedsDisplay];
}

@end
