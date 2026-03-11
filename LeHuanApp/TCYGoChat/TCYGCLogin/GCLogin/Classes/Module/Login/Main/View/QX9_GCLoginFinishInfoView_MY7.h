//
//  GCLoginFinishInfoView.h
//  GCLogin
//
//  Created by pst on 2022/1/19.
//

#import <UIKit/UIKit.h>
#import "QX9_GCLoginFinishInfoModel_MY7.h"

/** 页面类型 */
typedef NS_ENUM(NSUInteger, GCLoginFinishInfoViewType) {
    GCLoginFinishInfoViewNone = 0,// 未曾处理过
    GCLoginFinishInfoViewTypeNick,// 昵称视图
    GCLoginFinishInfoViewTypeSex,// 性别视图
    GCLoginFinishInfoViewTypeBirthday,// 生日视图
    GCLoginFinishInfoViewTypeInvite,// 邀请码视图
};

@protocol GCLoginFinishInfoViewDelegete <NSObject>
// 文字改变
-(void)finishInfo_textDidChangeWithText:(NSString *)text;
@end
@interface QX9_GCLoginFinishInfoView_MY7 : UIView

/**
 *  初始化
 *  viewType：页面样式
 */
-(instancetype)initWithViewType:(GCLoginFinishInfoViewType)viewType;

/** 点击回调 */
@property (nonatomic, copy) void(^didLoginFinishInfoViewActionHandle)(GCLoginFinishInfoViewType viewType);

/** textfiled */
@property (nonatomic, strong) UITextField *inputTF;

/** 数据 */
@property (nonatomic, strong) QX9_GCLoginFinishInfoModel_MY7 *infoModel;

// 设置文本和颜色
-(void)setplaceholdTitle:(NSString *)title color:(UIColor *)color;

/** delegate */
@property (nonatomic, weak) id <GCLoginFinishInfoViewDelegete> delegate;

// 设置随机昵称
-(void)setRandomNickname:(NSString *)nickname;

- (void)setInputText:(NSString *)text;

- (UIButton *)getNextBtn;

@end


