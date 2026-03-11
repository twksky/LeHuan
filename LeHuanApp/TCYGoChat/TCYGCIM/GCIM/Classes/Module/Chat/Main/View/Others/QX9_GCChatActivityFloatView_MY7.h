//
//  GCChatActivityFloatView.h
//  GCIM
//
//  Created by 桓征 on 2022/3/29.
//
//  活动浮窗

#import <UIKit/UIKit.h>

@class QX9_GCChatActivityFloatView_MY7;

@protocol GCChatActivityFloatViewDelegate <NSObject>

/// 点击浮窗
- (void)floatView:(QX9_GCChatActivityFloatView_MY7 *)floatView didSelectedActivityAtIndex:(NSInteger)index;

@end


@interface QX9_GCChatActivityFloatView_MY7 : UIView

/** 代理 */
@property (nonatomic, weak) id <GCChatActivityFloatViewDelegate> delegate;
//数据源
@property (nonatomic, strong) NSMutableArray<NSString *> *dataSource;
//底部页码器高度
@property (nonatomic, assign) CGFloat bottomSpacing;
//是否显示关闭按钮
@property (nonatomic, assign) BOOL showCloseBtn;
//页码器点大小，默认(3,3)
@property (nonatomic, assign) CGSize pageDotSize;
//页码器点间距，默认 2
@property (nonatomic, assign) CGFloat pageDotSpacing;
@end


@interface GCChatActivityFloatCell : UICollectionViewCell

/// 刷新cell
- (void)reloadCellWithImgUrl:(NSString *)imgUrl;
@end



