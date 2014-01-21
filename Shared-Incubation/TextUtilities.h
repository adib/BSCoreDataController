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

-(NSString*) stringByEscapingForHTML;
-(NSString*) stringByEscapingForCSV;
@end

@interface NSMutableString(TextUtilities)

-(void) escapeForHTML;

@end


@interface NSDate (TextUtilities)

+(NSDate*) dateWithFuzzyString:(NSString*) dateString;


@end

