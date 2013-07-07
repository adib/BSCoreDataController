//
//  BSSpeechTimerDocumentLogic.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 07-07-13.
//
//

#import "BSSpeechTimerDocumentLogic.h"

@implementation BSSpeechTimerDocumentLogic

+(NSString*) storeContentName
{
    return @"StoreContent";
}


+(NSString*) persistentStoreName
{
    return @"persistentStore";
}

+(NSString*) additionalContentName
{
    return @"additionalContent.plist";
}

+(NSString *)defaultPathExtension
{
    return @"speechTimer";
}

+(NSString *)defaultDocumentType
{
    return @"SpeechTimerDocument";
}

@end
