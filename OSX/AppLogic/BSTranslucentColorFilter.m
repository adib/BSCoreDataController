//
//  BSColorizeFilter.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 21-10-13.
//
//

#import "BSTranslucentColorFilter.h"

@implementation BSTranslucentColorFilter {
    CIFilter* _screenBlendFilter;
    CIFilter* _blurFilter;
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

-(CIFilter*) screenBlendFilter
{
    if (!_screenBlendFilter) {
        _screenBlendFilter = [CIFilter filterWithName:@"CIScreenBlendMode"];
        [_screenBlendFilter setDefaults];
    }
    return _screenBlendFilter;
}

-(CIFilter*) blurFilter
{
    if (!_blurFilter) {
        _blurFilter = [CIFilter filterWithName:@"CIGaussianBlur"];
        [_blurFilter setDefaults];
    }
    return _blurFilter;
}


-(CIImage*) outputImage
{
    CIFilter* screenBlendFilter = [self screenBlendFilter];
    CIFilter* blurFilter = [self blurFilter];

    [screenBlendFilter setValue:inputImage forKey:kCIInputImageKey];
    [screenBlendFilter setValue:[CIImage imageWithColor:inputColor] forKey:@"inputBackgroundImage"];
    CIImage* coloredImage = [screenBlendFilter valueForKey:kCIOutputImageKey];

    [blurFilter setValue:coloredImage forKey:kCIInputImageKey];
    [blurFilter setValue:inputRadius forKey:kCIInputRadiusKey];

    return [blurFilter valueForKey:kCIOutputImageKey];
}
    
     
@end
