//
//  GCRoomMatchMakingMicCollectionViewCell.m
//  GCRoom
//
//  Created by alfie on 2022/6/23.
//

#import "QX9_GCRoomMatchMakingMicCollectionViewCell_MY7.h"
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCPublic.h>
#import "GCRoomMicModel.h"

@interface QX9_GCRoomMatchMakingMicCollectionViewCell_MY7 () <QX9_GCRoomMicUserViewDelegate_MY7>

/** indexPath */
@property (nonatomic, strong) NSIndexPath            *indexPath;

/** 心动约会环节的数据 */
@property (nonatomic, weak) QX9_GCMatchMakingMicModel_MY7    *micData;

/** 左麦位 */
@property (nonatomic, strong) GCRoomMicModel         *leftMic;

/** 右麦位 */
@property (nonatomic, strong) GCRoomMicModel         *rightMic;

/** 心动Json */
@property (nonatomic, strong) MWAnimationView        *animationView;

/** 心动值文本 */
@property (nonatomic, strong) UILabel                *heartLb;

@end

#pragma mark - 🌺🌺Cell
@implementation QX9_GCRoomMatchMakingMicCollectionViewCell_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
                
        self.backgroundColor = UIColor.clearColor;

        // 左麦位
        _leftMicView = QX9_GCRoomMicUserView_MY7.new;
        _leftMicView.delegate = self;
        [self.contentView addSubview:_leftMicView];
        
        // 右麦位
        _rightMicView = QX9_GCRoomMicUserView_MY7.new;
        _rightMicView.delegate = self;
        [self.contentView addSubview:_rightMicView];

        // 布局
        [_leftMicView mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.top.bottom.offset(0);
            make.width.offset(GCGreaterScaleFloat(64));
            make.height.offset(79);
        }];
        
        [_rightMicView mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.right.offset(0);
            make.top.bottom.width.height.equalTo(self.leftMicView);
        }];
    }
    return self;
}

/// json
- (MWAnimationView *)animationView {
    if (!_animationView) {
        _animationView = MWAnimationView.new;
        _animationView.userInteractionEnabled = NO;
        _animationView.loopAnimationCount = -1;
        _animationView.contentMode = UIViewContentModeScaleAspectFit;
        _animationView.backgroundBehavior = MWLottieBackgroundBehaviorPauseAndRestore;
        [self.contentView addSubview:_animationView];
        [_animationView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.offset(0);
            make.top.offset(-2);
            make.width.height.offset(56);
        }];
    }
    return _animationView;
}

/// 心动值
- (UILabel *)heartLb {
    if (!_heartLb) {
        _heartLb = [[[[UILabel.new makeTextColor:UIColor.whiteColor] makeFont:GCFont_Regular(9)] makeAlignment:(NSTextAlignmentCenter)] makeNumberOfLines:2];
        [self.animationView addSubview:_heartLb];
        [_heartLb mas_makeConstraints:^(MASConstraintMaker *make) {
            make.center.offset(0);
        }];
    }
    return _heartLb;
}

#pragma mark - 绑定数据
/// 绑定数据
- (void)attachVm:(GCAudioRoomViewModel *)vm leftMicData:(GCRoomMicModel *)leftMic rightMicData:(GCRoomMicModel *)rightMic atIndexPath:(NSIndexPath *)indexPath {
    
    self.indexPath = indexPath;
    self.leftMic = leftMic;
    self.rightMic = rightMic;
    [self.leftMicView attachVm:vm micData:leftMic atIndex:leftMic.micId - 1];
    [self.rightMicView attachVm:vm micData:rightMic atIndex:rightMic.micId - 1];
    
    if (vm.room.isMatched) {
        // 心动约会，展示动画
        [self.animationView attachFileName:indexPath.item ? @"dating_hot2" : @"dating_hot1" bundle:GCRoomModuleService.assetsBundle];
        [self.animationView playWithCompletion:nil];
        [self updateHeart];
    } else {
        self.micData = nil;
        // 其他环节，隐藏动画
        MWRemoveView(_heartLb);
        MWRemoveView(_animationView);
    }
    
    // 监听热度，更新心动值
    __weak typeof(self) weakSelf = self;
    [self.KVOController unobserveAll];
    [self.KVOController observe:leftMic.member keyPath:MWProperty(leftMic.member, hot) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, QX9_GCRoomMember_MY7 *object, NSDictionary<NSString *,id> * _Nonnull change) {
        [weakSelf updateHeart];
    }];
    [self.KVOController observe:rightMic.member keyPath:MWProperty(rightMic.member, hot) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, QX9_GCRoomMember_MY7 *object, NSDictionary<NSString *,id> * _Nonnull change) {
        [weakSelf updateHeart];
    }];
}

/// 绑定心动约会环节数据
- (void)attachVm:(GCAudioRoomViewModel *)vm micData:(QX9_GCMatchMakingMicModel_MY7 *)micData atIndexPath:(NSIndexPath *)indexPath {
    self.micData = micData;
    [self attachVm:vm leftMicData:micData.leftMic rightMicData:micData.rightMic atIndexPath:indexPath];
}


#pragma mark - 更新UI
/// 更新心动值
- (void)updateHeart {
    if (!self.micData) return;
    NSMutableAttributedString *attribute = [[NSMutableAttributedString alloc] initWithString:@"心动值\n"];
    [attribute appendAttributedString:[[NSAttributedString alloc] initWithString:self.micData.displayHeartValue attributes:@{NSFontAttributeName : GCFont_GilroyMedium(12)}]];
    self.heartLb.attributedText = attribute;
}


#pragma mark - GCRoomMicUserViewDelegate
/// 点击麦位
- (void)micUserView:(QX9_GCRoomMicUserView_MY7 *)micUserView didSelectedMic:(GCRoomMicModel *)mic {
    if ([self.delegate respondsToSelector:@selector(cell:didSelectedItemOnMic:)]) {
        [self.delegate cell:self didSelectedItemOnMic:mic];
    }
}

/// 点击选择按钮
- (void)micUserView:(QX9_GCRoomMicUserView_MY7 *)micUserView didSelectedMatchBtnToMic:(GCRoomMicModel *)mic {
    if ([self.delegate respondsToSelector:@selector(cell:didSelectedMatchBtnToMic:)]) {
        [self.delegate cell:self didSelectedMatchBtnToMic:mic];
    }
}

@end


