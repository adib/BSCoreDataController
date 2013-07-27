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
    NSString* timeSeparator;
	UIFont* displayFont;
	CGSize	digitSize;
	NSTimeInterval displayedTime;
	BOOL displaySeparator;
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
		CGSize fontSize = [digit sizeWithFont:displayFont];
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
	CGRect myBounds = self.bounds;
    // Drawing code
	if (self.displayFont == nil) {
		self.displayFont = [UIFont boldSystemFontOfSize:myBounds.size.height];
		self.timeSeparator =@":";
		self.displaySeparator = YES;
	}
	
	CGSize separatorSize = [timeSeparator sizeWithFont:displayFont];
	
	
	int hrs=0,mins=0;
    float secs=0;
	BSSplitTimeInterval(displayedTime, &hrs, &mins, &secs);
	
	
	if (hrs == 0) {
		NSString* minutes = [NSString stringWithFormat:@"%02d",mins];
		NSString* seconds = [NSString stringWithFormat:@"%02d",(int)secs];
		CGSize partSize = CGSizeMake(digitSize.width * 2,digitSize.height);
		
		CGRect curRect;
		curRect.origin.x = (myBounds.size.width - partSize.width * 2 - separatorSize.width) / 2;
		curRect.origin.y = (myBounds.size.height - partSize.height) / 2;
		curRect.size = partSize;
		
		[minutes drawInRect:curRect withFont:displayFont];
		
		curRect.origin.x += curRect.size.width;
		curRect.size.width = separatorSize.width;
		if (displaySeparator) {
			[timeSeparator drawInRect:curRect withFont:displayFont];
		}
		
		curRect.origin.x += curRect.size.width;
		curRect.size = partSize;
		[seconds drawInRect:curRect withFont:displayFont];
		
		
	} else {
		[[UIColor blueColor] setStroke];
		//CGContextRef context = UIGraphicsGetCurrentContext();
		
		// TODO
		const CGFloat minFontSize = 10;
		const CGFloat smallDigitsFactor = 0.8f;
		NSString* hours   = [NSString stringWithFormat:@"%02d",hrs];
		NSString* minutes = [NSString stringWithFormat:@"%02d",mins];
		NSString* seconds = [NSString stringWithFormat:@"%02d",(int)secs];
		CGSize partSize = CGSizeMake(digitSize.width * 2,digitSize.height);
		CGSize smallPartSize = CGSizeMake(digitSize.width * 2 * smallDigitsFactor,digitSize.height * smallDigitsFactor);
		UIFont* smallPartFont = [displayFont fontWithSize:displayFont.pointSize * smallDigitsFactor];
		
		CGRect curRect;
		curRect.origin.x = (myBounds.size.width - partSize.width * 2 - separatorSize.width - smallPartSize.width) / 2;
		curRect.origin.y = (myBounds.size.height - partSize.height) / 2;
		curRect.size = partSize;
		
		//[hours drawInRect:curRect withFont:displayFont];
		[hours drawAtPoint:curRect.origin 
				  forWidth:curRect.size.width 
				  withFont:displayFont
			   minFontSize:minFontSize
			actualFontSize:nil
			 lineBreakMode:UILineBreakModeWordWrap 
		baselineAdjustment:UIBaselineAdjustmentNone];
		curRect.origin.x += curRect.size.width;
		curRect.size.width = separatorSize.width;
		if (displaySeparator) {
			[timeSeparator drawInRect:curRect withFont:displayFont];
		}
		
		curRect.origin.x += curRect.size.width;
		curRect.size = partSize;
		//[minutes drawInRect:curRect withFont:displayFont];
		CGSize minutesSize = [minutes drawAtPoint:curRect.origin 
					forWidth:curRect.size.width
					withFont:displayFont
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
		
		//[seconds drawInRect:curRect withFont:[displayFont fontWithSize:displayFont.pointSize * smallDigitsFactor]];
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

@synthesize displayedTime;
@synthesize timeSeparator;
@synthesize displaySeparator;
@synthesize displayFont;

-(void) setDisplayFont:(UIFont*) newFont
{
	if (newFont) {
		CGRect myBounds = self.bounds;
		CGFloat fontSize = myBounds.size.height;
		UIFont* f = [newFont fontWithSize:fontSize];
		//CGSize standardSize = [@"00:00xx" sizeWithFont:f forWidth:myBounds.size.width lineBreakMode:UILineBreakModeWordWrap];
		//displayFont = [[newFont fontWithSize:standardSize.height] retain];
		[@"00:00 xx" sizeWithFont:f minFontSize:10 actualFontSize:&fontSize forWidth:myBounds.size.width lineBreakMode:UILineBreakModeWordWrap];
		displayFont = [newFont fontWithSize:fontSize];
		[self calculateDigitSize];
	}
}

#if TARGET_OS_MAC && !TARGET_OS_IPHONE

-(BOOL)isFlipped
{
    return YES;
}
#endif // TARGET_OS_MAC && !TARGET_OS_IPHONE
@end
