//
//  GCRoomUnmatchedMicView.m
//  GCRoom
//
//  Created by alfie on 2022/6/27.
//

#import "QX9_GCRoomUnmatchedMicView_MY7.h"
#import <GCPublic/GCPublic.h>
#import "GCAudioRoomViewModel.h"
#import <GCPublic/GCUserAvatarView.h>

#pragma mark - 🌺🌺Cell
@interface GCRoomUnmatchedMicCollectionViewCell : UICollectionViewCell

/** 头像 */
@property (nonatomic, strong) GCUserAvatarView   *avatarView;

/** 静音icon */
@property (nonatomic, strong) UIImageView        *muteImgView;

/** indexPath */
@property (nonatomic, strong) NSIndexPath        *indexPath;

/** 数据源 */
@property (nonatomic, strong) GCRoomMicModel     *data;

@end

@implementation GCRoomUnmatchedMicCollectionViewCell

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
                
        self.backgroundColor = UIColor.clearColor;
        
        // 头像
        _avatarView = GCUserAvatarView.new;
        _avatarView.avatarSize = 26;
        [self.contentView addSubview:_avatarView];

        [_avatarView mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.top.centerX.offset(0);
            make.width.height.offset(34);
        }];
    }
    return self;
}


#pragma mark - Getter
/// 静音Icon
- (UIImageView *)muteImgView {
    if (!_muteImgView) {
        _muteImgView = UIImageView.new;
        [self.avatarView addSubview:_muteImgView];
        [_muteImgView mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.right.bottom.offset(-2);
            make.width.height.offset(12);
        }];
    }
    return _muteImgView;
}


#pragma mark - 绑定数据
- (void)attachData:(GCRoomMicModel *)data atIndexPath:(NSIndexPath *)indexPath {

    self.data = data;
    self.indexPath = indexPath;
    [self updateAvatar];
    [self updateMuteStatus];
    // KVO监听
    [self addKVO];
}


#pragma mark - KVO
- (void)addKVO {
    GCRoomMicModel *data = self.data;
    [self.KVOController unobserveAll];
    __weak typeof(self) weakSelf = self;
    // 监听麦位静音状态
    [self.KVOController observe:data keyPath:MWProperty(data, isMute) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, GCRoomMicModel *object, NSDictionary<NSString *,id> * _Nonnull change) {
        [weakSelf updateMuteStatus];
    }];
    // 监听麦位说话状态
    [self.KVOController observe:data keyPath:MWProperty(data, isSpeaking) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, GCRoomMicModel *object, NSDictionary<NSString *,id> * _Nonnull change) {
        MWSafePerformOnMainThead(^{
            [weakSelf updateSpeakingStatus];
        })
    }];
    // 监听用户头像
    [self.KVOController observe:data.member.user keyPath:MWProperty(data.member.user, avatar) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, QX9_GCRoomMember_MY7 *object, NSDictionary<NSString *,id> * _Nonnull change) {
        [weakSelf updateAvatar];
    }];
}


#pragma mark - 更新UI
/// 更新头像
- (void)updateAvatar {
    self.avatarView.avatar = self.data.member.user.avatar;
    //        self.avatarView.avatarDress = @"";
}

/// 更新静音状态
- (void)updateMuteStatus {
    if (self.data.isMute) {
        self.muteImgView.image = [GCRoomModuleService imageNamed:@"room_mic_mute"];
    } else {
        _muteImgView.image = nil;
    }
}

/// 更新说话状态
- (void)updateSpeakingStatus {
    if (self.data.isSpeaking) {
        if (self.avatarView.animationView.isAnimationPlaying) return;
        if (!self.data.isMute && self.data.member.familyRoomRole != GCFamilyRoomRoleAudience) {
            self.avatarView.animationView.hidden = NO;
            __weak typeof(self) weakSelf = self;
            [self.avatarView.animationView playWithPlayTimes:1 completeBlock:^(BOOL complete) {
                [weakSelf updateSpeakingStatus];
            }];
        }
        // 避免有时动画无法准确释放，这里每次做动画都重置为NO
        [self.data setSpeaking:NO];
    } else {
        // 播放中如果非静音且在麦上，保证至少有一次完整的json动画
        if (self.data.isMute || self.data.member.memberId <= 0) {
            [_avatarView stopAnimating];
        }
    }
}

@end


#pragma mark - 🌺🌺GCRoomUnmatchedMicView
@interface QX9_GCRoomUnmatchedMicView_MY7 () <UICollectionViewDelegate, UICollectionViewDataSource>

/** collection */
@property (nonatomic, strong) UICollectionView         *collectionView;

/** 数据 */
@property (nonatomic, strong) GCAudioRoomViewModel     *data;

@end


@implementation QX9_GCRoomUnmatchedMicView_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        
        self.backgroundColor = [UIColor.whiteColor colorWithAlphaComponent:0.1];
        [self roundCornerRadius:21 borderWidth:0 borderColor:nil];
        
        // collection
        UICollectionViewFlowLayout *layout = [UICollectionViewFlowLayout new];
        layout.minimumInteritemSpacing = 0;
        layout.minimumLineSpacing = 0;
        layout.itemSize = CGSizeMake(34, 34);
        _collectionView = [[UICollectionView alloc] initWithFrame:CGRectMake(10, 4, 0, 34) collectionViewLayout:layout];
        [_collectionView registerClass:GCRoomUnmatchedMicCollectionViewCell.class forCellWithReuseIdentifier:@"GCRoomUnmatchedMicCollectionViewCell"];
        _collectionView.delegate = self;
        _collectionView.dataSource = self;
        _collectionView.backgroundColor = UIColor.clearColor;
        [self addSubview:_collectionView];
        
        // 布局
        [_collectionView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.offset(10);
            make.right.offset(-10);
            make.top.offset(4);
            make.bottom.offset(-4);
        }];
    }
    return self;
}


#pragma mark -- UICollectionViewDelegate
- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return self.data.unmatchedMics.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    GCRoomUnmatchedMicCollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"GCRoomUnmatchedMicCollectionViewCell" forIndexPath:indexPath];
    [cell attachData:self.data.unmatchedMics[indexPath.row] atIndexPath:indexPath];
    return cell;
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    if ([self.delegate respondsToSelector:@selector(micView:didSelectedItemAtIndex:)]) {
        [self.delegate micView:self didSelectedItemAtIndex:indexPath.item];
    }
}


#pragma mark - 绑定数据
- (void)attachData:(GCAudioRoomViewModel *)data {
    self.data = data;
    // 更新麦位
    [self.collectionView reloadData];
}



@end
