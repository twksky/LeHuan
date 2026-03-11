//
//  LHLoginPrivacyUpView.h
//  LeHuanApp
//
//  Created by twksky on 2025/1/6.
//

//  登录首页 底部同意/不同意 隐私政策 view
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/** 操作类型 */
typedef NS_ENUM(NSUInteger, GCLoginAgreePrivacyViewType) {
    GCLoginAgreePrivacyViewTypeNone = 0,// 未曾处理过
    GCLoginAgreePrivacyViewTypeAgree,// 同意
    GCLoginAgreePrivacyViewTypeDisagree,// 不同意
    GCLoginAgreePrivacyViewTypePrivacyPolicy,// 隐私协议
    GCLoginAgreePrivacyViewTypeUserProtocol,// 用户协议
};

@interface LHLoginPrivacyUpView : UIView
/** 文本内容*/
@property (nonatomic, strong) NSString *contentString;
/** 点击回调 */
@property (nonatomic, copy) void(^didLoginAgreePrivacyViewActionHandle)(GCLoginAgreePrivacyViewType opType);
/**
 *  更新文本内容
 *  fullText
 *  channelString：运营商协议
 */
-(void)updateWithFullText:(NSString *)fullText channelString:(NSString *)channelString;
// 更新同意按钮选中状态
-(void)setAgreeBtnWithisSelected:(BOOL)isSelected;

@end

NS_ASSUME_NONNULL_END
