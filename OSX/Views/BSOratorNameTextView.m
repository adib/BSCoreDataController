//
//  BSOratorNameTextView.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 01-12-13.
//  Copyright (c) 2013 Basil Salad Software. All rights reserved.
//

#import "BSOratorNameTextView.h"

@implementation BSOratorNameTextView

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
	
    // Drawing code here.
}

// http://stackoverflow.com/questions/18674992/nstextfield-with-auto-suggestions-like-safaris-address-bar
- (NSRange)rangeForUserCompletion
{
    return NSMakeRange(0, [self.string length]);
}
@end
