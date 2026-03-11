//
//  GCGiftCountSelectView.h
//  GCPublic
//
//  Created by HuanZheng on 2022/1/24.
//
// 选择送出礼物个数控件

#import <UIKit/UIKit.h>

@class QX9_GCGiftAlertCountSelectItem_MY7;

typedef NS_ENUM(NSUInteger, GCGiftCountSelectViewType) {
    GCGiftCountSelectViewType_Common,///<
    GCGiftCountSelectViewType_Chat,///<IM
};

@protocol QX9_GCGiftCountSelectViewDelegate_MY7 <NSObject>
@optional
- (void)listViewDidShow;
- (void)listViewDidHidden;
- (void)inputViewWillShow;
- (void)inputViewWillHidden;
- (void)didInputCustomNum:(NSString *_Nonnull)text;
@end

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCGiftCountSelectView_MY7 : UIView

@property (nonatomic, weak) id<QX9_GCGiftCountSelectViewDelegate_MY7> delegate;

@property (nonatomic, copy) NSArray<QX9_GCGiftAlertCountSelectItem_MY7 *> *selectDataSource;
@property (nonatomic, assign) NSUInteger count;
///使用默认数据,设置yes覆盖selectDataSource
@property (nonatomic, assign) BOOL useAutoData;
@property (nonatomic, assign) GCGiftCountSelectViewType type;
@property (nonatomic, assign) int giftType;
//文本输入确认按钮名称
@property (nonatomic, copy) NSString *ensureBtnName;

/// 隐藏tableView
- (void)hideTableView;

@end

NS_ASSUME_NONNULL_END
