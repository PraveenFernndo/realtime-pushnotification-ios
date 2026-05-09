//
//  AppDelegate.h
//  pushNotificationTest
//
//  Created by Praveen Fernando on 2/23/26.
//

#import <UIKit/UIKit.h>
#import <CoreData/CoreData.h>
#import <PushKit/PushKit.h>


@interface AppDelegate : UIResponder

@property (readonly, strong) NSPersistentContainer *persistentContainer;
@property (strong, nonatomic) UIWindow *window;

- (void)saveContext;
-(void)scheduleLocalAlert;


@end

