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

@interface BSTimeIntervalView ()

@end

@implementation BSTimeIntervalView
{
	CGSize	_digitSize;
    CGRect _lastMeasuredBounds;
    NSDictionary* _measuredAttributes;
    NSDictionary* _measuredAttributesSmall;
}


- (id)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        // Initialization code
        self.timeSeparator = [NSLocale timeComponentSeparator];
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
    
    int hrs=0,mins=0;
    float secs=0;
	BSSplitTimeInterval(self.displayedTime, &hrs, &mins, &secs);
    if (!_measuredAttributes  || !CGRectEqualToRect(myBounds, _lastMeasuredBounds)) {
        if (!self.displayFont) {
#if TARGET_OS_IPHONE
            self.displayFont = [UIFont boldSystemFontOfSize:myBounds.size.height];
#else
            self.displayFont = [NSFont boldSystemFontOfSize:myBounds.size.height];
#endif
        }
#if TARGET_OS_IPHONE
        UIFont* baseFont = self.displayFont;
#else
        NSFont* baseFont = self.displayFont;
#endif
        
        NSMutableDictionary* measuredAttributes = [NSMutableDictionary new];
        NSMutableDictionary* measuredAttributesSmall = nil;
        int fontSize = ceilf(myBounds.size.height); // we only use integral font sizes here.
        CGSize standardSize;
        do {
#if TARGET_OS_IPHONE
            measuredAttributes[NSFontAttributeName] = [baseFont fontWithSize:fontSize];
#else
            measuredAttributes[NSFontAttributeName] = [NSFont fontWithDescriptor:[baseFont fontDescriptor] size:fontSize];

#endif
            measuredAttributesSmall[NSFontAttributeName] = measuredAttributes[NSFontAttributeName];
            
            standardSize = [@"00:00" sizeWithAttributes:measuredAttributes];
            if (hrs != 0) {
                const CGFloat smallDigitsFactor = 0.8f;
                if (!measuredAttributesSmall) {
                    measuredAttributesSmall = [NSMutableDictionary new];
                }
#if TARGET_OS_IPHONE
                UIFont* font = measuredAttributes[NSFontAttributeName];
#else
                NSFont* font = measuredAttributes[NSFontAttributeName];
#endif
                CGFloat fontSize = font.pointSize;
                CGFloat smallFontSize = floorf(fontSize * smallDigitsFactor);
#if TARGET_OS_IPHONE
                measuredAttributesSmall[NSFontAttributeName] = [font fontWithSize:smallFontSize];
#else
                measuredAttributesSmall[NSFontAttributeName] = [NSFont fontWithDescriptor:font.fontDescriptor size:smallFontSize];
#endif
                CGSize smallSize = [@"00" sizeWithAttributes:measuredAttributesSmall];
                CGSize totalSize;
                totalSize.height = MAX(standardSize.height, smallSize.height);
                totalSize.width = standardSize.width + smallSize.width;
                standardSize = totalSize;
            }
            
            fontSize--;
        } while(fontSize > 0 && (standardSize.width >= myBounds.size.width || standardSize.height >= myBounds.size.height));
        _measuredAttributes = measuredAttributes;
        _measuredAttributesSmall = measuredAttributesSmall;
        
        // calculate digit size
        _digitSize = CGSizeZero;
        for (int i=0; i<=9; i++) {
            NSString* digit = [NSString stringWithFormat:@"%d",i];
            CGSize fontSize = [digit sizeWithAttributes:measuredAttributes];
            if (_digitSize.width < fontSize.width) {
                _digitSize.width = fontSize.width;
            }
            if (_digitSize.height < fontSize.height) {
                _digitSize.height = fontSize.height;
            }
        }
#if TARGET_OS_IPHONE
        UIColor* textColor = self.textColor;
#else
        NSColor* textColor = self.textColor;
#endif
        if (textColor) {
            measuredAttributes[NSForegroundColorAttributeName] = textColor;
        }
        // record measured bounds
        _lastMeasuredBounds = myBounds;
    }
	
    NSDictionary* measuredAttributes = _measuredAttributes;
    NSString* timeSeparator = self.timeSeparator;
    
#if TARGET_OS_IPHONE
    UIColor* backgroundColor = self.backgroundColor;
#else
    NSColor* backgroundColor = self.backgroundColor;
#endif

    if (backgroundColor) {
        [backgroundColor setFill];
        CGContextFillRect(context, myBounds);
    }
    CGSize separatorSize = [timeSeparator sizeWithAttributes:measuredAttributes];
	
	if (hrs == 0) {
		NSString* minutes = [NSString stringWithFormat:@"%02d",mins];
		NSString* seconds = [NSString stringWithFormat:@"%02d",(int)secs];
		CGSize partSize = CGSizeMake(_digitSize.width * 2,_digitSize.height);
		
		CGRect curRect;
		curRect.origin.x = myBounds.origin.x + (myBounds.size.width - partSize.width * 2 - separatorSize.width) / 2;
		curRect.origin.y = myBounds.origin.y + (myBounds.size.height - partSize.height) / 2;
		curRect.size = partSize;
		
        [minutes drawInRect:curRect withAttributes:measuredAttributes];
		
		curRect.origin.x += curRect.size.width;
		curRect.size.width = separatorSize.width;
		if (self.separatorDisplayed) {
            [self.timeSeparator drawInRect:curRect withAttributes:measuredAttributes];
		} else {
            // DDLogDebug(@"Separator not displayed");
        }
		
		curRect.origin.x += curRect.size.width;
		curRect.size = partSize;
        [seconds drawInRect:curRect withAttributes:measuredAttributes];
	} else {
		NSString* hours   = [NSString stringWithFormat:@"%02d",hrs];
		NSString* minutes = [NSString stringWithFormat:@"%02d",mins];
		NSString* seconds = [NSString stringWithFormat:@"%02d",(int)roundf(secs)];
		CGSize partSize = CGSizeMake(_digitSize.width * 2,_digitSize.height);
		
        NSDictionary* measuredAttributesSmall = _measuredAttributesSmall;
        CGSize secondsSize = [seconds sizeWithAttributes:measuredAttributesSmall];

		CGRect curRect;
		curRect.origin.x = myBounds.origin.x + (myBounds.size.width - partSize.width * 2 - separatorSize.width - secondsSize.width) / 2;
		curRect.origin.y = myBounds.origin.y + (myBounds.size.height - partSize.height) / 2;
		curRect.size = partSize;
		
        [hours drawAtPoint:curRect.origin withAttributes:measuredAttributes];
		curRect.origin.x += curRect.size.width;
		curRect.size.width = separatorSize.width;
		if (self.separatorDisplayed) {
            [self.timeSeparator drawInRect:curRect withAttributes:measuredAttributes];
		}
		
		curRect.origin.x += curRect.size.width;
		curRect.size = partSize;
        CGSize minutesSize = [minutes sizeWithAttributes:measuredAttributes];
        [minutes drawInRect:(CGRect){.origin = curRect.origin, .size = minutesSize} withAttributes:measuredAttributes];
		curRect.origin.x += curRect.size.width;
#ifndef NDEBUG
		/*
		NSLog(@"%s:%d %s maxHeight:%f height: %f pointSize:%f capHeight: %f ascender: %f descender:%f",__FILE__,__LINE__,__FUNCTION__,
			  minutesSize.height,
			  secondsSize.height,
			  smallPartFont.pointSize,
		smallPartFont.capHeight,
			  smallPartFont.descender);
		 */
#endif
		curRect.origin.y += minutesSize.height - secondsSize.height*1.05f;
		curRect.size = secondsSize;
		
        [seconds drawInRect:(CGRect){.origin=curRect.origin,.size=secondsSize} withAttributes:measuredAttributesSmall];
	}
}


- (void)dealloc
{
}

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
        [self willChangeValueForKey:@"displayedTime"];
        _displayedTime = displayedTime;
        [self didChangeValueForKey:@"displayedTime"];
        
#if TARGET_OS_IPHONE
        [self setNeedsDisplay];
#else
        [self setNeedsDisplay:YES];
#endif
    }
}

@synthesize timeSeparator = _timeSeparator;

#if TARGET_OS_MAC && !TARGET_OS_IPHONE
-(BOOL)isFlipped
{
    return YES;
}
#endif // TARGET_OS_MAC && !TARGET_OS_IPHONE

@end
