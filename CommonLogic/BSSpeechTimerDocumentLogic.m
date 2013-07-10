//
//  BSSpeechTimerDocumentLogic.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 07-07-13.
//
//
#import <CoreData/CoreData.h>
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


-(void) prepopulateInManagedObjectContext:(NSManagedObjectContext*) objectContext
{
    NSURL* filePath = [[NSBundle mainBundle] URLForResource:@"Preload" withExtension:@"plist"];
    NSDictionary* preloadDict = [NSDictionary dictionaryWithContentsOfURL:filePath];
    [preloadDict enumerateKeysAndObjectsUsingBlock:^(NSString* entityName, NSArray* recordArray, BOOL *stop) {
        for (NSDictionary* entityRecord in recordArray) {
            NSManagedObject* obj = [NSEntityDescription insertNewObjectForEntityForName:entityName inManagedObjectContext:objectContext];
            [entityRecord enumerateKeysAndObjectsUsingBlock:^(NSString* attribute, id value, BOOL *stop) {
                [obj setValue:value forKey:attribute];
            }];
        }
    }];
}

@end
