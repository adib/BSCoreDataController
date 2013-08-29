//
//  BSDisplayTextField.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 28-08-13.
//
//
#import "FoundationAdditions.h"
#import "BSDisplayTextField.h"

@implementation BSDisplayTextField

+(NSParagraphStyle*) defaultParagraphStyle
{
    static NSParagraphStyle* style;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSMutableParagraphStyle* paragraphStyle = [[NSParagraphStyle defaultParagraphStyle] mutableCopy];
        paragraphStyle.lineBreakMode = NSLineBreakByClipping;
        style = [paragraphStyle copy];
    });
    return style;
}

-(void)setFrameSize:(NSSize)newSize
{
    const BOOL adjustsFontSizeToFitWidth = self.adjustsFontSizeToFitWidth;
    NSRect oldFrame;
    if (adjustsFontSizeToFitWidth) {
        oldFrame = [self frame];
    }
    [super setFrameSize:newSize];
    if (adjustsFontSizeToFitWidth ) {
        
        NSFont* lastFittingFont = self.font;
        
        NSString* text = self.stringValue;
        NSMutableDictionary* attributes = [NSMutableDictionary new];
        attributes[NSParagraphStyleAttributeName] = [[self class] defaultParagraphStyle];
        attributes[NSFontAttributeName] = lastFittingFont;
        
        int fontSize;;
        // first check if the last fitting font indeed fits or not
        NSSize textSize = [text sizeWithAttributes:attributes];
        if (textSize.width >= newSize.width || textSize.height >= newSize.height) {
            fontSize = roundf(newSize.height * 0.6);
        } else {
            fontSize = roundf(lastFittingFont.pointSize);
        }
        
        const CGFloat newArea = newSize.width*newSize.height;
        BOOL increasing = newArea > oldFrame.size.width*oldFrame.size.height;
        
        do {
            increasing ? fontSize++ : fontSize--;
            NSFont* font = [NSFont fontWithDescriptor:lastFittingFont.fontDescriptor size:fontSize];
            attributes[NSFontAttributeName] = font;
            textSize = [text sizeWithAttributes:attributes];
            if (textSize.width <= newSize.width && textSize.height <= newSize.height) {
                if (!increasing) {
                    // the first fitting size after sizing down
                    break;
                }
            } else if(increasing) {
                // text size already bigger than frame size
                break;
            }
            lastFittingFont = font;
        } while (fontSize > 0);
        self.font = lastFittingFont;
        
     /*
      http://stackoverflow.com/questions/3324354/how-can-i-tell-nstextfield-to-autoresize-its-font-size-to-fit-its-text
      TODO:
      If the new size is greater than the old size, use an increment counter variable, else use a decrement counter variable.
      Try to find the biggest/smallest font size (as according to the resize direction) that still fits the text field.
      Then set the font property to that font.
      */
    }
}

@end
