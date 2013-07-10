//
//  TextUtilities.h
//  Scuttlebutt
//
//  Created by Sasmito Adibowo on 04-12-12.
//  Copyright (c) 2012 Basil Salad Software. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface NSString (TextUtilities)

- (NSString *)stringByRemovingCharactersInSet:(NSCharacterSet*)characterSet;

- (NSString *) MD5String;


@end

@interface NSMutableString(TextUtilities)

-(void) escapeForHTML;

@end


void BSSplitTimeInterval(NSTimeInterval time,int* hours,int* minutes,int* seconds);
