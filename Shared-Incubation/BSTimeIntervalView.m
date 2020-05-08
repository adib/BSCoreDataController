//
//  TimeIntervalView.m
//  Sandbox
//
//  Created by Sasmito Adibowo on 11/01/2009.
//  Copyright 2009 Arcle Technologies. All rights reserved.
//


#if !__has_feature(objc_arc)
#error Need automatic reference counting to compile this.
#endif

#import "FoundationAdditions.h"
#import "BSTimeIntervalView.h"
#import "TextUtilities.h"
#import "TimeUtilities.h"
#import "BSTimeIntervalFormatter.h"

@interface BSTimeIntervalView ()
// TODO: accessibility

@end

void BSTimeIntervalView_CalculateStandardStrings(NSString** outTimeComponentSeparator, NSString** outStandardShortTimeString, NSString** outStandardLongTimeString)
{
    static NSString* timeComponentSeparator;
    static NSString* standardShortTimeString;
    static NSString* standardLongTimeString;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        BSTimeIntervalFormatter* timeIntervalFormatter = [BSTimeIntervalFormatter defaultInstance];

        // 59 minutes 59 seconds
        NSTimeInterval standardShortTime = 59 * 60 + 59;
        // 23 hours 59 minutes 59 seconds
        NSTimeInterval standardLongTime = 23 * 60*60 + standardShortTime;
        timeComponentSeparator = [NSLocale timeComponentSeparator];
        /// use the time component separator as left/right margin buffers for the time display
        standardShortTimeString = [NSString stringWithFormat:@"%@%@%@",timeComponentSeparator,[timeIntervalFormatter stringFromTimeInterval:standardShortTime],timeComponentSeparator];
        standardLongTimeString = [NSString stringWithFormat:@"%@%@%@",timeComponentSeparator,[timeIntervalFormatter stringFromTimeInterval:standardLongTime],timeComponentSeparator];
    });
    if(outTimeComponentSeparator) {
        *outTimeComponentSeparator = timeComponentSeparator;
    }
    if(outStandardShortTimeString) {
        *outStandardShortTimeString = standardShortTimeString;
    }
    if (outStandardLongTimeString) {
        *outStandardLongTimeString = standardLongTimeString;
    }
}

#if TARGET_OS_IPHONE
typedef UIFont XXFont;
#else
typedef NSFont XXFont;
#endif

@implementation BSTimeIntervalView
{
    CGRect _lastMeasuredBounds;
    CGSize _intrinsicSize;
    NSDictionary* _measuredAttributes;
}


- (id)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
    }
    return self;
}


- (void)drawRect:(CGRect)rect
{
    
#if TARGET_OS_IPHONE
    const CGContextRef context = UIGraphicsGetCurrentContext();
#else
    const CGContextRef context = [[NSGraphicsContext currentContext] graphicsPort];
#endif
	CGRect myBounds = self.bounds;
    
    CGFloat horizontalInsetRatio = self.horizontalInsetRatio;
    if (horizontalInsetRatio >= 0) {
        CGRect newBounds = myBounds;
        CGFloat offset = roundf(myBounds.size.width * horizontalInsetRatio);
        myBounds.origin.x += offset;
        myBounds.size.width -= offset * 2;
        newBounds = myBounds;
    }
    
    BSTimeIntervalFormatter* timeIntervalFormatter = [BSTimeIntervalFormatter defaultInstance];
    
    NSString* timeComponentSeparator = nil;
    NSString* standardShortTimeString = nil;
    NSString* standardLongTimeString = nil;
    BSTimeIntervalView_CalculateStandardStrings(&timeComponentSeparator, &standardShortTimeString, &standardLongTimeString);
    const NSTimeInterval displayedTime = self.displayedTime;
    
    [self calculateMetrics];

    NSDictionary* measuredAttributes = _measuredAttributes;
    
#if TARGET_OS_IPHONE
    UIColor* backgroundColor = self.backgroundColor;
#else
    NSColor* backgroundColor = self.backgroundColor;
#endif

    if (backgroundColor) {
        [backgroundColor setFill];
        CGContextFillRect(context, myBounds);
    }
    
    NSString* timeString = [NSString stringWithFormat:@"\t%@",[timeIntervalFormatter stringFromTimeInterval:displayedTime]];
    NSMutableAttributedString* attributedTimeString = [[NSMutableAttributedString alloc] initWithString:timeString attributes:measuredAttributes];
    timeString = [attributedTimeString string];
    [attributedTimeString beginEditing];
    if(!self.separatorDisplayed) {
        // hide the minute separator using clear color
        NSRange separatorRange = [timeString rangeOfString:timeComponentSeparator options:NSCaseInsensitiveSearch|NSDiacriticInsensitiveSearch];
        if (separatorRange.location != NSNotFound) {
#if TARGET_OS_IPHONE
            UIColor* clearColor = [UIColor clearColor];
#else
            NSColor* clearColor = [NSColor clearColor];
#endif
            NSMutableDictionary* separatorAttributes = [measuredAttributes mutableCopy];
            separatorAttributes[NSForegroundColorAttributeName] = clearColor;
            [attributedTimeString setAttributes:separatorAttributes range:separatorRange];
        }
    }
    
    [attributedTimeString endEditing];

    NSStringDrawingContext* timeStringDrawingContext = [NSStringDrawingContext new];
    const NSStringDrawingOptions stringDrawingOptions = NSStringDrawingUsesLineFragmentOrigin ;
    CGRect timeStringRect = [attributedTimeString boundingRectWithSize:myBounds.size options:stringDrawingOptions context:timeStringDrawingContext];
    
    CGRect drawingRect;
    drawingRect.size.width = timeStringRect.size.width;
    drawingRect.size.height = timeStringRect.size.height;
    drawingRect.origin.x = timeStringRect.origin.x;
    drawingRect.origin.y = timeStringRect.origin.y + (myBounds.size.height - timeStringRect.size.height) / 2;
    
    [attributedTimeString drawWithRect:drawingRect options:stringDrawingOptions context:timeStringDrawingContext];
}


-(void) newStringDrawingOptions {
    
}

-(BOOL)isOpaque
{
    return NO;
}


-(CGSize)intrinsicContentSize
{
    if (_intrinsicSize.width == 0 || _intrinsicSize.height == 0) {
        XXFont* baseFont = self.displayFont;
        #if TARGET_OS_IPHONE
        CGFloat fontSize = [[UIFont preferredFontForTextStyle:UIFontTextStyleBody] pointSize];
        #else
        CGFloat fontSize = [NSFont systemFontSize];
        #endif

        NSString* standardLongTimeString = nil;
        BSTimeIntervalView_CalculateStandardStrings(nil, nil, &standardLongTimeString);

        
        NSMutableDictionary* measuredAttributes = [NSMutableDictionary new];
        CGSize standardSize;
#if TARGET_OS_IPHONE
        measuredAttributes[NSFontAttributeName] = [baseFont fontWithSize:fontSize];
#else
        measuredAttributes[NSFontAttributeName] = [NSFont fontWithDescriptor:[baseFont fontDescriptor] size:fontSize];
#endif
        standardSize = [standardLongTimeString sizeWithAttributes:measuredAttributes];
        standardSize.width = ceilf(standardSize.width/2) * 2;
        standardSize.height = ceilf(standardSize.height/2) * 2;
        _intrinsicSize = CGSizeMake(MAX(standardSize.width, 4), MAX(standardSize.height, 4));
    }
    return _intrinsicSize;
}

- (void)dealloc
{
}

-(void) calculateMetrics
{
    CGRect myBounds = self.bounds;
        // measure attributes if needed
    if (!_measuredAttributes  || !CGRectEqualToRect(myBounds, _lastMeasuredBounds)) {
        NSString* timeComponentSeparator = nil;
        NSString* standardShortTimeString = nil;
        NSString* standardLongTimeString = nil;
        BSTimeIntervalView_CalculateStandardStrings(&timeComponentSeparator, &standardShortTimeString, &standardLongTimeString);

        const NSTimeInterval oneHour = 60*60;
        const NSTimeInterval displayedTime = self.displayedTime;

#if TARGET_OS_IPHONE
        UIFont* baseFont = self.displayFont;
#else
        NSFont* baseFont = self.displayFont;
#endif
        
        CGSize maxSize = myBounds.size;

        NSMutableDictionary* measuredAttributes = [NSMutableDictionary new];
        int fontSize = ceilf(myBounds.size.height); // we only use integral font sizes here.
        CGSize standardSize;
        do {
#if TARGET_OS_IPHONE
            measuredAttributes[NSFontAttributeName] = [baseFont fontWithSize:fontSize];
#else
            measuredAttributes[NSFontAttributeName] = [NSFont fontWithDescriptor:[baseFont fontDescriptor] size:fontSize];
#endif
            if (displayedTime >= oneHour) {
                standardSize = [standardLongTimeString sizeWithAttributes:measuredAttributes];
            } else {
                standardSize = [standardShortTimeString sizeWithAttributes:measuredAttributes];
            }
            standardSize.width = ceilf(standardSize.width/2) * 2;
            standardSize.height = ceilf(standardSize.height/2) * 2;

            fontSize--;
        } while(fontSize > 0 && (standardSize.width >= maxSize.width || standardSize.height >= maxSize.height));
        _measuredAttributes = measuredAttributes;
        
#if TARGET_OS_IPHONE
        UIColor* textColor = self.textColor;
#else
        NSColor* textColor = self.textColor;
#endif
        if (textColor) {
            measuredAttributes[NSForegroundColorAttributeName] = textColor;
        }

        NSMutableParagraphStyle* paragraphStyle = [NSMutableParagraphStyle new];
        if ([timeComponentSeparator length] >= 1) {
            // http://stackoverflow.com/a/33488904/199360

            NSRange firstCharRange = [timeComponentSeparator rangeOfComposedCharacterSequenceAtIndex:0];
            if (firstCharRange.location != NSNotFound) {
                NSCharacterSet* delimiterCharset = [NSCharacterSet characterSetWithCharactersInString:[timeComponentSeparator substringWithRange:firstCharRange]];
                NSDictionary* tabOptions =@{NSTabColumnTerminatorsAttributeName:delimiterCharset};
                if (displayedTime >= oneHour) {
                    NSTextTab* tab1 = [[NSTextTab alloc] initWithTextAlignment:NSTextAlignmentCenter location:myBounds.size.width / 3 options:tabOptions];

                    paragraphStyle.tabStops = @[tab1];
                } else {
                    NSTextTab* centerTab = [[NSTextTab alloc] initWithTextAlignment:NSTextAlignmentCenter location:myBounds.size.width / 2 options:tabOptions];
                    paragraphStyle.tabStops = @[centerTab];
                }
            }
        }
        measuredAttributes[NSParagraphStyleAttributeName] = paragraphStyle;

        // record measured bounds
        _lastMeasuredBounds = myBounds;
    }
}



#pragma mark Property Access

-(void)setSeparatorDisplayed:(BOOL)separatorDisplayed
{
    if (_separatorDisplayed != separatorDisplayed) {
        _separatorDisplayed = separatorDisplayed;
#if TARGET_OS_IPHONE
        [self setNeedsDisplay];
#else
        [self setNeedsDisplay:YES];
#endif
    }
}


@synthesize displayedTime = _displayedTime;

-(void)setDisplayedTime:(NSTimeInterval)displayedTime
{
    if (_displayedTime != displayedTime) {
        NSTimeInterval oldDisplayedTime = _displayedTime;
        [self willChangeValueForKey:@"displayedTime"];
        _displayedTime = displayedTime;
        [self didChangeValueForKey:@"displayedTime"];
        
        const NSTimeInterval oneHour = 60*60;
        if ( (oldDisplayedTime < oneHour && displayedTime >= oneHour) ||
             (oldDisplayedTime >= oneHour && displayedTime < oneHour) ) {
            _measuredAttributes = nil;
        }
#if TARGET_OS_IPHONE
        [self setNeedsDisplay];
#else
        [self setNeedsDisplay:YES];
#endif
    }
}


#if !TARGET_OS_IPHONE
-(BOOL)isFlipped
{
    return YES;
}

@synthesize backgroundColor = _backgroundColor;

-(void) setBackgroundColor:(NSColor*) bgColor
{
    if (_backgroundColor != bgColor) {
        _backgroundColor = bgColor;
        _measuredAttributes = nil;
        [self setNeedsDisplay:YES];
    }
}

@synthesize textColor = _textColor;

-(void) setTextColor:(NSColor*) txColor
{
    if (_textColor != txColor) {
        _textColor = txColor;
        _measuredAttributes = nil;
        [self setNeedsDisplay:YES];
    }
}
#endif // TARGET_OS_MAC && !TARGET_OS_IPHONE

@synthesize displayFont = _displayFont;

-(void)setDisplayFont:(XXFont *)displayFont
{
    if (_displayFont != displayFont) {
        _displayFont = displayFont;
        _intrinsicSize = CGSizeZero;
        [self invalidateIntrinsicContentSize];
        #if TARGET_OS_IPHONE
                [self setNeedsDisplay];
        #else
                [self setNeedsDisplay:YES];
        #endif
    }
}

-(XXFont *)displayFont
{
    if (!_displayFont) {
#if TARGET_OS_IPHONE
        CGFloat fontSize = [[UIFont preferredFontForTextStyle:UIFontTextStyleBody] pointSize];
        _displayFont = [UIFont monospacedDigitSystemFontOfSize:fontSize weight:UIFontWeightMedium];
#else
        CGFloat fontSize = [NSFont systemFontSize];
        if(@available(macOS 10.11, *)) {
            _displayFont = [NSFont monospacedDigitSystemFontOfSize:fontSize weight:NSFontWeightMedium];
        } else {
            _displayFont = [NSFont systemFontOfSize:fontSize];
        }
#endif
    }
    return _displayFont;
}
@end
