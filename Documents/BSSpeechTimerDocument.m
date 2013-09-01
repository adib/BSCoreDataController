//
//  BSSpeechTimerDocumentIOS.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 07-07-13.
//
//

#import <CoreData/CoreData.h>

#import "BSSpeechTimerDocument.h"

@interface BSSpeechTimerDocument ()


@end

@implementation BSSpeechTimerDocument

+(NSString*) defaultFileName
{
    return @"Default.speechTimer";
}

-(void) prepopulate
{
    NSManagedObjectContext* objectContext = self.managedObjectContext;
    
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

#pragma mark Property Access


@end
