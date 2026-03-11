//
//  GCGiftComboView.h
//  GCGift
//
//  Created by xqh on 2022/3/29.
//

#import <UIKit/UIKit.h>
#import <GCPublic/GCGiftModel.h>

typedef NS_ENUM(NSUInteger, GCGiftComboViewType) {
    GCGiftComboViewType_Normal, ///< 礼物页面
    GCGiftComboViewType_Chat, ///<消息页面
};


@interface QX9_GCGiftComboView_MY7 : UIView


- (void)hide;


+ (instancetype _Nullable )showGiftComboViewWithReqModel:(GCGiftSendReqModel *_Nullable)reqModel type:(GCGiftComboViewType)type frame:(CGRect)frame inView:(UIView *_Nullable)view complete:(void (^ _Nullable)(BOOL isSuccess))complete;


@end

