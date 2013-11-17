//
//  BSCoreDataController.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 09-11-13.
//
//

#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>

/**
 Base class for library-type applications that manages a single Core Data stack inside its Application Support folder. If NSDocument-based implementation gives you too much trouble and you want your CoreData objects to sync with your iOS app, use this instead of basing off NSDocument  / UIManagedDocument.
 @author Sasmito Adibowo
 */
@interface BSCoreDataController : NSObject

/**
 Designated initializer. Will create the container folders if necessary.
 */

-(id) initWithFilePackageURL:(NSURL*) fileURL;

/**
 Creates a default URL.
 */
-(id) init;

/**
 The primary managed object context.
 */
@property (nonatomic,readonly) NSManagedObjectContext* managedObjectContext;

- (BOOL)configurePersistentStoreCoordinatorForURL:(NSURL *)storeURL ofType:(NSString *)fileType modelConfiguration:(NSString *)configuration storeOptions:(NSDictionary *)storeOptions error:(NSError **)error;

@property (nonatomic, copy) NSDictionary *persistentStoreOptions;

/** 
 Override to return YES if you want to sync with iCloud
 */
+ (BOOL) usesUbiquitousStorage;

+ (NSString *) storeContentName;

+ (NSString *) persistentStoreName;

/**
 Override this to return the default file package name.
 */
+ (NSString*) filePackageName;

- (NSString *) persistentStoreTypeForFileType:(NSString *)fileType;

- (void) openWithCompletionHandler:(void (^)(BOOL success))completionHandler;

- (void) closeWithCompletionHandler:(void (^)(BOOL success))completionHandler;

- (void) handleError:(NSError *)error userInteractionPermitted:(BOOL)userInteractionPermitted;

-(void) persistentStoreCoordinatorDidImportUbiquitousContentChanges:(NSNotification*) notification;
-(void) persistentStoreCoordinatorStoresWillChange:(NSNotification*) notification;
-(void) persistentStoreCoordinatorStoresDidChange:(NSNotification*) notification;

/**
 Override to setup the initial data in the context; executed within that context's block.
 */
-(void) setupInitialDataInManagedObjectContext:(NSManagedObjectContext*) objectContext;

@end

extern NSString* const BSCoreDataControllerStoresWillChangeNotification;
extern NSString* const BSCoreDataControllerStoresDidChangeNotification;

extern NSString* const BSCoreDataControllerDidMergeFromUbiquitousContentChanges;


