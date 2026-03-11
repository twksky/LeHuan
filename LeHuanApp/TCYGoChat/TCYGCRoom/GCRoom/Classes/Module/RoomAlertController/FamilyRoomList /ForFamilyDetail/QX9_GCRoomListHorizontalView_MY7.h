//
//  GCRoomListHorizontalView.h
//  GCRoom
//
//  Created by xqh on 2022/4/26.
//

#import <UIKit/UIKit.h>
@class QX9_GCRoomModel_MY7,MWAnimationView;

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCRoomListHorizontalView_MY7 : UIView

@property (nonatomic, strong) NSArray *dataSource;

@end


@interface GCRoomListHorizontalCell : UICollectionViewCell


@property (nonatomic, strong) UIImageView *roomAvatarImgV;

@property (nonatomic, strong) UILabel *roomName;

@property (nonatomic, strong) UIButton *permissBtn;

@property (nonatomic, strong) MWAnimationView *voiceAniView;

- (void)attachData:(QX9_GCRoomModel_MY7 *)roomModel;

@end

NS_ASSUME_NONNULL_END
