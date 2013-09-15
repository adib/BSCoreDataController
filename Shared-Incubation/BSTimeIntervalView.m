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

@property (nonatomic,strong) NSDictionary* measuredAttributes;

@property (nonatomic,strong) NSDictionary* measuredAttributesSmall;

@end

@implementation BSTimeIntervalView
{
	CGSize	_digitSize;
    CGRect _lastMeasuredBounds;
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
    
    if (!self.measuredAttributes || !CGRectEqualToRect(myBounds, _lastMeasuredBounds)) {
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
        CGFloat fontSize = myBounds.size.height;
        CGSize standardSize;
        do {
#if TARGET_OS_IPHONE
            measuredAttributes[NSFontAttributeName] = [baseFont fontWithSize:fontSize];
#else
            measuredAttributes[NSFontAttributeName] = [NSFont fontWithDescriptor:[baseFont fontDescriptor] size:fontSize];

#endif
            standardSize = [@"00:0000" sizeWithAttributes:measuredAttributes];
            fontSize--;
        } while(fontSize > 0 && (standardSize.width >= myBounds.size.width || standardSize.height >= myBounds.size.height));
        self.measuredAttributes = measuredAttributes;
        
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
	
    NSDictionary* measuredAttributes = self.measuredAttributes;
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
	
	int hrs=0,mins=0;
    float secs=0;
	BSSplitTimeInterval(self.displayedTime, &hrs, &mins, &secs);
    // [textColor setFill];
	if (hrs == 0) {
		NSString* minutes = [NSString stringWithFormat:@"%02d",mins];
		NSString* seconds = [NSString stringWithFormat:@"%02d",(int)secs];
		CGSize partSize = CGSizeMake(_digitSize.width * 2,_digitSize.height);
		
		CGRect curRect;
		curRect.origin.x = (myBounds.size.width - partSize.width * 2 - separatorSize.width) / 2;
		curRect.origin.y = (myBounds.size.height - partSize.height) / 2;
		curRect.size = partSize;
		
        [minutes drawInRect:curRect withAttributes:measuredAttributes];
		
		curRect.origin.x += curRect.size.width;
		curRect.size.width = separatorSize.width;
		if (self.separatorDisplayed) {
            [self.timeSeparator drawInRect:curRect withAttributes:measuredAttributes];
		} else {
            // BSDebugLog(@"Separator not displayed");
        }
		
		curRect.origin.x += curRect.size.width;
		curRect.size = partSize;
        [seconds drawInRect:curRect withAttributes:measuredAttributes];
	} else {
		
		// TODO
		NSString* hours   = [NSString stringWithFormat:@"%02d",hrs];
		NSString* minutes = [NSString stringWithFormat:@"%02d",mins];
		NSString* seconds = [NSString stringWithFormat:@"%02d",(int)secs];
		CGSize partSize = CGSizeMake(_digitSize.width * 2,_digitSize.height);
		
        NSDictionary* measuredAttributesSmall = self.measuredAttributesSmall;
        CGSize secondsSize = [seconds sizeWithAttributes:measuredAttributesSmall];

		CGRect curRect;
		curRect.origin.x = (myBounds.size.width - partSize.width * 2 - separatorSize.width - secondsSize.width) / 2;
		curRect.origin.y = (myBounds.size.height - partSize.height) / 2;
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


-(void)setMeasuredAttributes:(NSDictionary *)measuredAttributes
{
    if (_measuredAttributes != measuredAttributes) {
        _measuredAttributesSmall = nil;
        _measuredAttributes = measuredAttributes;
    }
}


-(NSDictionary *)measuredAttributesSmall
{
    if (!_measuredAttributesSmall) {
        const CGFloat smallDigitsFactor = 0.8f;

        NSMutableDictionary* attr = [self.measuredAttributes mutableCopy];
#if TARGET_OS_IPHONE
        UIFont* font = attr[NSFontAttributeName];
#else
        NSFont* font = attr[NSFontAttributeName];
#endif
        CGFloat fontSize = font.pointSize;
        CGFloat smallFontSize = floorf(fontSize * smallDigitsFactor);
#if TARGET_OS_IPHONE
        attr[NSFontAttributeName] = [font fontWithSize:smallFontSize];
#else
        attr[NSFontAttributeName] = [NSFont fontWithDescriptor:font.fontDescriptor size:smallFontSize];
#endif
        _measuredAttributesSmall = attr;
    }
    return _measuredAttributesSmall;
}



#if TARGET_OS_MAC && !TARGET_OS_IPHONE
-(BOOL)isFlipped
{
    return YES;
}
#endif // TARGET_OS_MAC && !TARGET_OS_IPHONE

@end
