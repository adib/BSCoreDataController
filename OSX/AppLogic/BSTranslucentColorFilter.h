//
//  BSColorizeFilter.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 21-10-13.
//
//

#import <QuartzCore/QuartzCore.h>

@interface BSTranslucentColorFilter : CIFilter

@property (nonatomic,strong) CIColor* inputColor;

@property (nonatomic,strong) CIImage* inputImage;

@property (nonatomic,readonly) CIImage* outputImage;

@property (nonatomic,strong) NSNumber* inputRadius;

@end
