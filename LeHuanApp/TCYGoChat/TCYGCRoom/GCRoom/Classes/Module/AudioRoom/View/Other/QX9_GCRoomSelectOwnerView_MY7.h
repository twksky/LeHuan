//
//  GCRoomSelectOwnerView.h
//  GCRoom
//
//  Created by alfie on 2022/4/21.
//
//  选择房主退出房间的弹窗

#import <UIKit/UIKit.h>

//@class GCRoomSelectOwnerView;
//
//@protocol GCRoomSelectOwnerViewDelegate <NSObject>
//
///// 选中回调
//- (void)selectOwnerView:(GCRoomSelectOwnerView *)selectOwnerView didSelectedItemAtIndex:(NSInteger)index;
//
//@end


@interface QX9_GCRoomSelectOwnerView_MY7 : UIView

/** 代理 */
//@property (nonatomic, weak) id <GCRoomSelectOwnerViewDelegate>  delegate;

/** 获取当前选中的index */
@property (nonatomic, assign) NSInteger   selectedIndex;

/// 绑定数据
- (void)attachData:(NSArray *)data;

@end



