//
//  BSColorizeFilter.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 21-10-13.
//
//

#import "BSTranslucentColorFilter.h"

@implementation BSTranslucentColorFilter {
    CIFilter* _blurFilter;
    CIFilter* _softLightFilter;
}

/*
-(void)setDefaults
{
    [super setDefaults];
}
 */

@synthesize inputColor;

/*
-(void)setInputColor:(CIColor *)c
{
    if (c != inputColor) {
        [self willChangeValueForKey:@"inputColor"];
        _inputColor = c;
        [self didChangeValueForKey:@"inputColor"];
        [self setValue:[CIImage imageWithColor:color] forKey:@"inputBackgroundImage"];
    }
}

 */
@synthesize inputImage;

@synthesize inputRadius;

#pragma mark -

-(CIFilter*) blurFilter
{
    if (!_blurFilter) {
        _blurFilter = [CIFilter filterWithName:@"CIGaussianBlur"];
        [_blurFilter setDefaults];
    }
    return _blurFilter;
}

-(CIFilter*) softLightFilter
{
    if (!_softLightFilter) {
        _softLightFilter = [CIFilter filterWithName:@"CISoftLightBlendMode"];
        [_softLightFilter setDefaults];
    }
    return _softLightFilter;
}

-(CIImage*) outputImage
{
    CIFilter* blurFilter = [self blurFilter];
    CIFilter* softLightFilter = [self softLightFilter];
    [softLightFilter setValue:inputImage forKey:kCIInputImageKey];
    [softLightFilter setValue:[CIImage imageWithColor:inputColor] forKey:kCIInputBackgroundImageKey];
    
    CIImage* coloredImage = [softLightFilter valueForKey:kCIOutputImageKey];

    [blurFilter setValue:coloredImage forKey:kCIInputImageKey];
    [blurFilter setValue:inputRadius forKey:kCIInputRadiusKey];

    return [blurFilter valueForKey:kCIOutputImageKey];
}
    
     
@end
