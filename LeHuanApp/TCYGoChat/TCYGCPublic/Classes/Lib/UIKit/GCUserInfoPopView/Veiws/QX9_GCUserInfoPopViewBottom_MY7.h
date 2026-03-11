//
//  GCUserInfoPopViewBottom.h
//  GCRoom
//
//  Created by xqh on 2022/4/13.
//
// 语聊房 用户信息 底部功能界面

#import <UIKit/UIKit.h>
#import <GCPublic/GCDefines_Enum.h>



NS_ASSUME_NONNULL_BEGIN


@protocol QX9_GCUserInfoPopViewBottomDelegate_MY7 <NSObject>

- (void)didClickFunctionType:(GCUserInfoFuncType)funcType;

@end

@interface QX9_GCUserInfoPopViewBottom_MY7 : UIView

@property (nonatomic, weak) id<QX9_GCUserInfoPopViewBottomDelegate_MY7> delegate;

@property (nonatomic, strong,readonly) NSArray *funcTypeArray;

- (void)loadFuncTypeArrayData:(NSArray *)funcTypeArray gender:(GCGenderType)gender;

///是否在第一行
+ (BOOL)inLine1WithType:(GCUserInfoFuncType)type;

@end

NS_ASSUME_NONNULL_END
