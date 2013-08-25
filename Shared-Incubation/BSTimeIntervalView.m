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


#import "BSTimeIntervalView.h"
#import "TextUtilities.h"
#import "TimeUtilities.h"

@implementation BSTimeIntervalView
{
	CGSize	digitSize;
    CGRect _lastMeasuredBounds;
#if TARGET_OS_IPHONE
    UIFont* _measuredFont;
#else
    NSFont* _measuredFont;
#endif
    NSDictionary* _measuredAttributes;
}


- (id)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        // Initialization code
    }
    return self;
}

-(void) calculateDigitSize {
	digitSize = CGSizeZero;
	for (int i=0; i<=9; i++) {
		NSString* digit = [NSString stringWithFormat:@"%d",i];
		CGSize fontSize = [digit sizeWithFont:_measuredFont];
		if (digitSize.width < fontSize.width) {
			digitSize.width = fontSize.width;
		}
		if (digitSize.height < fontSize.height) {
			digitSize.height = fontSize.height;
		}
	}
}


- (void)drawRect:(CGRect)rect
{
    const CGContextRef context = UIGraphicsGetCurrentContext();
    
	CGRect myBounds = self.bounds;
    
    if (!_measuredFont || !CGRectEqualToRect(myBounds, _lastMeasuredBounds)) {
        if (!self.displayFont) {
            self.displayFont = [UIFont boldSystemFontOfSize:myBounds.size.height];
        }
        UIFont* baseFont = self.displayFont;
		CGFloat fontSize = myBounds.size.height;
        UIFont* f = [baseFont fontWithSize:fontSize];
		//CGSize standardSize = [@"00:00xx" sizeWithFont:f forWidth:myBounds.size.width lineBreakMode:UILineBreakModeWordWrap];
		//displayFont = [[newFont fontWithSize:standardSize.height] retain];
		[@"00:0000" sizeWithFont:f minFontSize:10 actualFontSize:&fontSize forWidth:myBounds.size.width lineBreakMode:UILineBreakModeWordWrap];
		_measuredFont = [baseFont fontWithSize:fontSize];
		[self calculateDigitSize];
        _lastMeasuredBounds = myBounds;
    }
	
    UIColor* backgroundColor = self.backgroundColor;
    UIColor* textColor = self.textColor;

    if (backgroundColor) {
        [backgroundColor setFill];
        CGContextFillRect(context, myBounds);
    }
    
    
	CGSize separatorSize = [timeSeparator sizeWithFont:_measuredFont];
	
	
	int hrs=0,mins=0;
    float secs=0;
	BSSplitTimeInterval(self.displayedTime, &hrs, &mins, &secs);
	
    [textColor setFill];
	if (hrs == 0) {
		NSString* minutes = [NSString stringWithFormat:@"%02d",mins];
		NSString* seconds = [NSString stringWithFormat:@"%02d",(int)secs];
		CGSize partSize = CGSizeMake(digitSize.width * 2,digitSize.height);
		
		CGRect curRect;
		curRect.origin.x = (myBounds.size.width - partSize.width * 2 - separatorSize.width) / 2;
		curRect.origin.y = (myBounds.size.height - partSize.height) / 2;
		curRect.size = partSize;
		
		[minutes drawInRect:curRect withFont:_measuredFont];
		
		curRect.origin.x += curRect.size.width;
		curRect.size.width = separatorSize.width;
		if (self.separatorDisplayed) {
			[self.timeSeparator drawInRect:curRect withFont:_measuredFont];
		}
		
		curRect.origin.x += curRect.size.width;
		curRect.size = partSize;
		[seconds drawInRect:curRect withFont:_measuredFont];
	} else {
		//CGContextRef context = UIGraphicsGetCurrentContext();
		
		// TODO
		const CGFloat minFontSize = 10;
		const CGFloat smallDigitsFactor = 0.8f;
		NSString* hours   = [NSString stringWithFormat:@"%02d",hrs];
		NSString* minutes = [NSString stringWithFormat:@"%02d",mins];
		NSString* seconds = [NSString stringWithFormat:@"%02d",(int)secs];
		CGSize partSize = CGSizeMake(digitSize.width * 2,digitSize.height);
		CGSize smallPartSize = CGSizeMake(digitSize.width * 2 * smallDigitsFactor,digitSize.height * smallDigitsFactor);
		UIFont* smallPartFont = [_measuredFont fontWithSize:_measuredFont.pointSize * smallDigitsFactor];
		
		CGRect curRect;
		curRect.origin.x = (myBounds.size.width - partSize.width * 2 - separatorSize.width - smallPartSize.width) / 2;
		curRect.origin.y = (myBounds.size.height - partSize.height) / 2;
		curRect.size = partSize;
		
		//[hours drawInRect:curRect withFont:_measuredFont];
		[hours drawAtPoint:curRect.origin 
				  forWidth:curRect.size.width 
				  withFont:_measuredFont
			   minFontSize:minFontSize
			actualFontSize:nil
			 lineBreakMode:UILineBreakModeWordWrap 
		baselineAdjustment:UIBaselineAdjustmentNone];
		curRect.origin.x += curRect.size.width;
		curRect.size.width = separatorSize.width;
		if (self.separatorDisplayed) {
			[self.timeSeparator drawInRect:curRect withFont:_measuredFont];
		}
		
		curRect.origin.x += curRect.size.width;
		curRect.size = partSize;
		//[minutes drawInRect:curRect withFont:_measuredFont];
		CGSize minutesSize = [minutes drawAtPoint:curRect.origin 
					forWidth:curRect.size.width
					withFont:_measuredFont
				 minFontSize:minFontSize
			  actualFontSize:nil
			   lineBreakMode:UILineBreakModeWordWrap 
		  baselineAdjustment:UIBaselineAdjustmentNone];
	
		
		CGSize secondsSize = [seconds sizeWithFont:smallPartFont
									   minFontSize:minFontSize 
									actualFontSize:nil
										  forWidth:smallPartSize.width
									 lineBreakMode:UILineBreakModeWordWrap 
								];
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
		
		//[seconds drawInRect:curRect withFont:[_measuredFont fontWithSize:_measuredFont.pointSize * smallDigitsFactor]];
		[seconds drawAtPoint:curRect.origin 
				  forWidth:secondsSize.width
				  withFont:smallPartFont
			   minFontSize:minFontSize
			actualFontSize:nil 
			 lineBreakMode:UILineBreakModeWordWrap
		baselineAdjustment:UIBaselineAdjustmentNone];

	}
}


- (void)dealloc
{
}


-(void)setSeparatorDisplayed:(BOOL)separatorDisplayed
{
    if (_separatorDisplayed != separatorDisplayed) {
        _separatorDisplayed = separatorDisplayed;
        [self setNeedsDisplay];
    }
}


@synthesize displayedTime = _displayedTime;

-(void)setDisplayedTime:(NSTimeInterval)displayedTime
{
    if (_displayedTime != displayedTime) {
        _displayedTime = displayedTime;
        [self setNeedsDisplay];
    }
}

@synthesize timeSeparator;



#if TARGET_OS_MAC && !TARGET_OS_IPHONE

-(BOOL)isFlipped
{
    return YES;
}
#endif // TARGET_OS_MAC && !TARGET_OS_IPHONE
@end
