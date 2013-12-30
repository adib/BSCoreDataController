//
//  BSOverlayGrabHandleView.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 30-12-13.
//  Copyright (c) 2013 Basil Salad Software. All rights reserved.
//

#import "BSOverlayGrabHandleView.h"

@interface BSOverlayGrabHandleViewLayer : CALayer

/**
 Glow position along the vertical axis, between 0..1
 */
@property (nonatomic) float verticalPosition;

@end

@implementation BSOverlayGrabHandleViewLayer {
    CGGradientRef _gradient;
    UIImage* _image;
}


-(void)dealloc
{
    if (_gradient) {
        CGGradientRelease(_gradient);
    }
}


-(UIImage*) image
{
    if (!_image) {
        _image = [UIImage imageNamed:@"BSTimerFlagGrabHandle"];
    }
    return _image;
}

-(CGGradientRef) gradient
{
    if (!_gradient) {
        CGColorSpaceRef colorSpace = CGColorSpaceCreateDeviceRGB();
        //// Gradient Declarations
        NSArray* gradientColors = [NSArray arrayWithObjects:
                                   (id)[UIColor whiteColor].CGColor,
                                   (id)[UIColor colorWithRed: 0.833 green: 0.833 blue: 0.833 alpha: 1].CGColor,
                                   (id)[UIColor colorWithRed: 0.667 green: 0.667 blue: 0.667 alpha: 1].CGColor, nil];
        CGFloat gradientLocations[] = {0, 0.50, 1};
        CGGradientRef gradient = CGGradientCreateWithColors(colorSpace, (__bridge CFArrayRef)gradientColors, gradientLocations);
        _gradient = gradient;
        CGColorSpaceRelease(colorSpace);
    }
    return _gradient;
}


- (void)drawInContext:(CGContextRef)context
{
    float verticalPosition = self.verticalPosition;
    CGRect bounds = self.bounds;
    CGFloat magnitude = (bounds.size.width + bounds.size.height) / 2;
    CGFloat startRadius = magnitude / 4;
    CGFloat endRadius = magnitude ;
    CGPoint centerPoint = CGPointMake((bounds.size.width - bounds.origin.x) / 2,(bounds.size.height - bounds.origin.y) *  (3 * verticalPosition - 1));
    
    CGGradientRef gradient = [self gradient];
    UIGraphicsPushContext(context);
    [[self image] drawInRect:bounds blendMode:kCGBlendModeNormal alpha:1];
    CGContextSetBlendMode(context, kCGBlendModeSourceIn);
    CGContextDrawRadialGradient(context, gradient, centerPoint, startRadius, centerPoint, endRadius, kCGGradientDrawsBeforeStartLocation | kCGGradientDrawsAfterEndLocation);

    UIGraphicsPopContext();
}


+ (BOOL) needsDisplayForKey:(NSString *) key
{
    if ([key isEqualToString:@"verticalPosition"]) {
        return YES;
    }
    return [super needsDisplayForKey:key];
}

@end

// ---

@interface BSOverlayGrabHandleView ()
@end

@implementation BSOverlayGrabHandleView {
}

- (id)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        // Initialization code
    }
    return self;
}

+(Class)layerClass
{
    return [BSOverlayGrabHandleViewLayer class];
}
@end
