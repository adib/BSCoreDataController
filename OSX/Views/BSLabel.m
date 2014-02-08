//
//  BSLabel.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 08-02-14.
//  Copyright (c) 2014 Basil Salad Software. All rights reserved.
//

#import "BSLabel.h"

@interface BSLabel ()
    @property (nonatomic,strong,readonly) NSMutableDictionary* textAttributes;
@end

@implementation BSLabel {
    NSString* _stringValue;
    NSSize _lastSize;
}


-(NSFont*) fontForWidth:(CGFloat) width
{
    
    // http://stackoverflow.com/questions/3324354/how-can-i-tell-nstextfield-to-autoresize-its-font-size-to-fit-its-text
    NSString* text = self.stringValue;
    NSMutableDictionary* attributes = [self.textAttributes mutableCopy];
    NSFont* originalFont = attributes[NSFontAttributeName];
    NSFont* lastFittingFont = originalFont;
    int lastFittingFontSize;
    int fontSize;
    NSSize currentSize = self.bounds.size;
    currentSize.width = width;
    
    // first check if the last fitting font indeed fits or not
    NSSize textSize = [text sizeWithAttributes:attributes];
    if (textSize.width > currentSize.width || textSize.height > currentSize.height) {
        lastFittingFontSize = fontSize = roundf(currentSize.height * 0.6);
    } else {
        lastFittingFontSize = fontSize = roundf(lastFittingFont.pointSize);
    }
    
    BOOL increasing = textSize.width <= currentSize.width && textSize.height <= currentSize.height;
    do {
        increasing ? fontSize++ : fontSize--;
        //NSFont* font = [NSFont fontWithDescriptor:lastFittingFont.fontDescriptor size:fontSize];
        NSFont* font = [NSFont fontWithName:lastFittingFont.fontName size:fontSize];
        
        attributes[NSFontAttributeName] = font;
        textSize = [text sizeWithAttributes:attributes];
        
        if (increasing) {
            if (textSize.width > currentSize.width || textSize.height > currentSize.height) {
                break;
            }
        } else {
            if (textSize.height <= currentSize.height && textSize.width <= currentSize.width) {
                lastFittingFont = font;
                break;
            }
        }
        lastFittingFont = font;
    } while (fontSize > 0);
    if (lastFittingFontSize != fontSize) {
        return lastFittingFont;
    }
    return originalFont;
}


-(void) calculateTextAttributes
{
    /*
    NSFont* (^defaultFont)() = ^{
        NSFont* font = self.font;
        if (!font) {
            font = [NSFont systemFontOfSize:[NSFont systemFontSize]];
        }
        return font;
    };
     */

    NSRect currentBounds = self.bounds;
    NSSize currentSize = currentBounds.size;
    
    NSMutableDictionary* textAttributes = self.textAttributes;

    NSString* text = self.stringValue;
    if (!CGSizeEqualToSize(currentSize, _lastSize)) {
        _lastSize = currentSize;
        self.textAttributes[NSFontAttributeName] = [self fontForWidth:currentSize.width];
        /*
        // http://stackoverflow.com/questions/3324354/how-can-i-tell-nstextfield-to-autoresize-its-font-size-to-fit-its-text
        
        NSMutableDictionary* attributes = [NSMutableDictionary new];
        
        NSFont* lastFittingFont = defaultFont();
        //NSFont* originalFont = lastFittingFont;
        int lastFittingFontSize;
        
        //attributes[NSParagraphStyleAttributeName] = [[self class] defaultParagraphStyle];
        attributes[NSFontAttributeName] = lastFittingFont;
        
        int fontSize;
        // first check if the last fitting font indeed fits or not
        NSSize textSize = [text sizeWithAttributes:attributes];
        if (textSize.width > currentSize.width || textSize.height > currentSize.height) {
            lastFittingFontSize = fontSize = roundf(currentSize.height * 0.6);
        } else {
            lastFittingFontSize = fontSize = roundf(lastFittingFont.pointSize);
        }
        
        BOOL increasing = textSize.width <= currentSize.width && textSize.height <= currentSize.height;
        do {
            increasing ? fontSize++ : fontSize--;
            //NSFont* font = [NSFont fontWithDescriptor:lastFittingFont.fontDescriptor size:fontSize];
            NSFont* font = [NSFont fontWithName:lastFittingFont.fontName size:fontSize];
            
            attributes[NSFontAttributeName] = font;
            textSize = [text sizeWithAttributes:attributes];
            
            if (increasing) {
                if (textSize.width > currentSize.width || textSize.height > currentSize.height) {
                    break;
                }
            } else {
                if (textSize.height <= currentSize.height && textSize.width <= currentSize.width) {
                    lastFittingFont = font;
                    break;
                }
            }
            lastFittingFont = font;
        } while (fontSize > 0);
        if (lastFittingFontSize != fontSize) {
            textAttributes[NSFontAttributeName] = lastFittingFont;
        }
         */
    }

    /*
    if (!textAttributes[NSFontAttributeName]) {
        textAttributes[NSFontAttributeName] = defaultFont();
    }
     */
}

- (id)initWithFrame:(NSRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        // Initialization code here.
    }
    return self;
}



- (void)drawRect:(NSRect)dirtyRect
{
    [super drawRect:dirtyRect];
    NSString* stringValue = self.stringValue;
    if (stringValue.length > 0) {
        [self.textColor set];
        [self calculateTextAttributes];
        [self.stringValue drawInRect:self.bounds withAttributes:self.textAttributes];
    }
    
    // Drawing code here.
}

-(NSSize)intrinsicContentSize
{
    NSString* stringValue = self.stringValue;
    if (stringValue.length > 0) {
        NSRect parentBounds = self.superview.bounds;
        NSFont* font = [self fontForWidth:parentBounds.size.width];
        return [stringValue sizeWithAttributes:@{NSFontAttributeName: font}];
    }
    return NSZeroSize;
}

/*
-(CGFloat)baselineOffsetFromBottom
{
    NSString* stringValue = self.stringValue;
    if (stringValue.length > 0) {
        [self calculateTextAttributes];
        NSDictionary* textAttributes = self.textAttributes;
        NSFont* font = textAttributes[NSFontAttributeName];
        NSSize textSize = [stringValue sizeWithAttributes:textAttributes];
        return -font.descender;
    }
    return 0;
}
*/

#pragma mark Property Access

-(void)setFrameSize:(NSSize)newSize
{
    NSRect oldFrame = self.frame;
    [super setFrameSize:newSize];
    if (oldFrame.size.height != newSize.height) {
        [self invalidateIntrinsicContentSize];
    }
}

-(void)setStringValue:(NSString *)aString
{
    if (aString != _stringValue) {
        [self willChangeValueForKey:@"stringValue"];
        _stringValue = [aString copy];
        [self didChangeValueForKey:@"stringValue"];
        [self setObjectValue:_stringValue];
        [self invalidateIntrinsicContentSize];
        [self setNeedsDisplay];
    }
}


-(NSString *)stringValue
{
    return _stringValue;
}


-(NSFont *)font
{
    return self.textAttributes[NSFontAttributeName];
}


-(void)setFont:(NSFont *)fontObj
{
    NSMutableDictionary* textAttributes = self.textAttributes;
    NSFont* oldFont = textAttributes[NSFontAttributeName];
    if (oldFont != fontObj) {
        [self willChangeValueForKey:@"font"];
        if (fontObj) {
            textAttributes[NSFontAttributeName] = fontObj;
        } else {
            [textAttributes removeObjectForKey:NSFontAttributeName];
        }
        [self didChangeValueForKey:@"font"];
        _lastSize = NSZeroSize; // invalidate lastSize
        [self invalidateIntrinsicContentSize];
        [self setNeedsDisplay];
    }
}



-(void)setTextColor:(NSColor *)textColor
{
    NSMutableDictionary* textAttributes = self.textAttributes;
    NSColor* old = textAttributes[NSForegroundColorAttributeName];
    if (old != textColor) {
        [self willChangeValueForKey:@"font"];
        if (textColor) {
            textAttributes[NSForegroundColorAttributeName] = textColor;
        } else {
            [textAttributes removeObjectForKey:NSForegroundColorAttributeName];
        }
        [self didChangeValueForKey:@"font"];
        [self setNeedsDisplay];
    }
}


-(NSColor *)textColor
{
    return self.textAttributes[NSForegroundColorAttributeName];
}


@synthesize textAttributes = _textAttributes;

-(NSMutableDictionary *)textAttributes
{
    if (!_textAttributes) {
        _textAttributes = [NSMutableDictionary dictionaryWithCapacity:2];
        _textAttributes[NSFontAttributeName] = [NSFont systemFontOfSize:[NSFont systemFontSize]];
    }
    return _textAttributes;
}
@end
