//
//  GCChatSettingViewModel.h
//  GCIM
//
//  Created by xqh on 2022/2/21.
//

#import <Foundation/Foundation.h>
#import "TCYGCChatViewModel.h"


NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCChatSettingViewModel_MY7 : NSObject

@property (nonatomic, strong) NSMutableArray *dataSource;
@property (nonatomic, strong) NSMutableArray *familyDataSource;

///是否需要刷新列表
@property (assign, nonatomic, readonly) BOOL isNeedRefreshUI;

@property (nonatomic, strong) GCChatViewModel *chatVm;
@property (nonatomic, strong) UINavigationController *navigationController;


/// 获取源数据
- (void)getData;

- (void)updateOffLineItemStatus:(BOOL)open;
@end

NS_ASSUME_NONNULL_END
