//
//  GCChatSearchViewController.h
//  GCIM
//
//  Created by 轻风 on 2022/1/12.
//
//  搜索联系人、消息 控制器

#import "GCBaseTableViewController.h"


typedef NS_ENUM(NSUInteger, GCChatSearchViewControllerType) {
    GCChatSearchViewControllerType_Nomal, ///<默认，搜用户及消息
    GCChatSearchViewControllerType_Message,///< 搜消息，more
    GCChatSearchViewControllerType_User,///<搜用户，more
};

@interface QX9_GCChatSearchViewController_MY7 : GCBaseTableViewController


///界面类型
@property (nonatomic, assign) GCChatSearchViewControllerType viewType;

@property (nonatomic, copy) NSString *keyword;

@end


