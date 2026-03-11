//
//  GCRoomMatchMakingMicView.m
//  GCRoom
//
//  Created by alfie on 2022/6/22.
//

#import "QX9_GCRoomMatchMakingMicView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <MWUIKit/MWScrollLabel.h>
#import "QX9_GCRoomMatchMakingMicCollectionViewCell_MY7.h"
#import "QX9_GCCompereView_MY7.h"
#import "QX9_GCRoomUnmatchedMicView_MY7.h"

@interface QX9_GCRoomMatchMakingMicView_MY7 () <QX9_GCCompereViewDelegate_MY7, QX9_GCRoomMatchMakingMicCollectionViewCellDelegate_MY7, QX9_GCRoomUnmatchedMicViewDelegate_MY7, MWScrollLabelDelegate, UICollectionViewDelegate, UICollectionViewDataSource>

/** 背景 */
@property (nonatomic, strong) UIImageView            *backgroundImgView;

/** 主持人视图 */
@property (nonatomic, strong) QX9_GCCompereView_MY7          *hostView;

/** 问号按钮 */
@property (nonatomic, strong) UIButton               *questbtn;

/** collection */
@property (nonatomic, strong) UICollectionView       *collectionView;

/** 流程操作按钮 */
@property (nonatomic, strong) UIButton               *operationBtn;

/** 结束游戏按钮 */
@property (nonatomic, strong) UIButton               *endBtn;

/** 未配对列表 */
@property (nonatomic, strong) QX9_GCRoomUnmatchedMicView_MY7 *unmatchedView;

/** 气泡跑马灯 */
@property (nonatomic, strong) MWScrollLabel          *scrollLabel;

/** 跑马灯数据 */
@property (nonatomic, strong) MWScrollLabelItem      *scrollLabelItem;

/** 数据 */
@property (nonatomic, strong) GCAudioRoomViewModel   *data;

@end


@implementation QX9_GCRoomMatchMakingMicView_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
//        room_matchMaking_mic_bubble
        // 背景
        _backgroundImgView = UIImageView.new;
        _backgroundImgView.image = [GCRoomModuleService imageNamed:@"room_matchMaking_mic_bg"];
        [self addSubview:_backgroundImgView];
        
        // 主持人
        _hostView = [[QX9_GCCompereView_MY7 alloc] initWithType:GCCompereViewType_Dating];
        _hostView.delegate = self;
        [self addSubview:_hostView];
        
        // 问号
        [self addSubview:self.questbtn];
        
        // collection
        UICollectionViewFlowLayout *layout = [UICollectionViewFlowLayout new];
        CGFloat item_W = (int)((Screen_W-GCScaleFloat(79))/2.0);
        layout.minimumInteritemSpacing = 0;
        layout.minimumLineSpacing = 0;
        layout.itemSize = CGSizeMake(item_W, 79);
        layout.sectionInset = UIEdgeInsetsMake(0, GCScaleFloat(20), 0, GCScaleFloat(20));
        _collectionView = [[UICollectionView alloc] initWithFrame:CGRectMake(0, 51, Screen_W, 172) collectionViewLayout:layout];
        [_collectionView registerClass:QX9_GCRoomMatchMakingMicCollectionViewCell_MY7.class forCellWithReuseIdentifier:@"GCRoomMatchMakingMicCollectionViewCell"];
        _collectionView.delegate = self;
        _collectionView.dataSource = self;
        _collectionView.backgroundColor = UIColor.clearColor;
        [self addSubview:_collectionView];

        // 布局
        [_backgroundImgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.offset(0);
        }];
        
        [_hostView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.offset(16);
            make.top.offset(6);
            make.height.offset(40);
            make.right.offset(-50);
        }];        
    }
    return self;
}

- (void)dealloc {
    [_scrollLabel endScroll];
}


#pragma mark - Getter
/// 流程操作按钮
- (UIButton *)operationBtn {
    if (!_operationBtn) {
        _operationBtn = UIButton.new;
        [_operationBtn setBackgroundImage:[GCRoomModuleService imageNamed:@"room_matchMaking_mic_operationBtn"] forState:UIControlStateNormal];
        [_operationBtn setTitle:@"参与游戏" forState:UIControlStateNormal];
        _operationBtn.titleLabel.font = GCFont_Semibold(14);
        [_operationBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        [_operationBtn addTarget:self action:@selector(operationBtnAction) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:_operationBtn];
    }
    return _operationBtn;
}

/// 结束游戏按钮
- (UIButton *)endBtn {
    if (!_endBtn) {
        _endBtn = UIButton.new;
        [_endBtn setBackgroundImage:[GCRoomModuleService imageNamed:@"room_matchMaking_mic_endBtn"] forState:UIControlStateNormal];
        [_endBtn setTitle:@"结束游戏" forState:UIControlStateNormal];
        _endBtn.titleLabel.font = GCFont_Semibold(14);
        [_endBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        [_endBtn addTarget:self action:@selector(endBtnAction) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:_endBtn];
    }
    return _endBtn;
}

/// 未配对列表
- (QX9_GCRoomUnmatchedMicView_MY7 *)unmatchedView {
    if (!_unmatchedView) {
        _unmatchedView = QX9_GCRoomUnmatchedMicView_MY7.new;
        _unmatchedView.delegate = self;
        [self addSubview:_unmatchedView];
    }
    return _unmatchedView;
}

/// 问号按钮
- (UIButton *)questbtn {
    if (!_questbtn) {
        _questbtn = [UIButton new];
        [_questbtn setImage:[GCRoomModuleService imageNamed:@"room_playroom_quest"] forState:UIControlStateNormal];
        [_questbtn addTarget:self action:@selector(questAction) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:_questbtn];
        [_questbtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.offset(-7);
            make.top.offset(0);
            make.width.height.offset(34);
        }];
    }
    return _questbtn;
}

/// 跑马灯文字
- (MWScrollLabel *)scrollLabel {
    if (!_scrollLabel) {
        _scrollLabel = MWScrollLabel.new;
        _scrollLabel.delegate = self;
        _scrollLabel.frame = CGRectMake(0, 0, 135, 33);
        _scrollLabel.insets = UIEdgeInsetsMake(4, 6, 9, 6);
        _scrollLabel.font = GCFont_Semibold(12);
        _scrollLabel.textColor = GCColor_Main;
        _scrollLabel.image = [GCRoomModuleService imageNamed:@"room_matchMaking_mic_bubble"];
        [self addSubview:_scrollLabel];
    }
    return _scrollLabel;
}


#pragma mark -- UICollectionViewDelegate
- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    if (self.data.room.isMatched) {
        return self.data.matchMakingMics.count;
    }
    return 4;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    QX9_GCRoomMatchMakingMicCollectionViewCell_MY7 *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"GCRoomMatchMakingMicCollectionViewCell" forIndexPath:indexPath];
    cell.delegate = self;
    // 心动约会环节
    if (self.data.room.isMatched) {
        QX9_GCMatchMakingMicModel_MY7 *model = self.data.matchMakingMics[indexPath.item];
        [cell attachVm:self.data micData:model atIndexPath:indexPath];
        return cell;
    }
    // 其他环节
    // 每组Cell由两个麦位构成，index需要*2
    NSInteger index = indexPath.row * 2;
    GCRoomMicModel *leftMic = self.data.memberMics.count > (index) ? self.data.memberMics[index] : nil;
    GCRoomMicModel *rightMic = self.data.memberMics.count > (index + 1) ? self.data.memberMics[index + 1] : nil;
    [cell attachVm:self.data leftMicData:leftMic rightMicData:rightMic atIndexPath:indexPath];
    return cell;
}


#pragma mark - 绑定数据
- (void)attachData:(GCAudioRoomViewModel *)data {
    self.data = data;
    // 更新主持人
    self.hostView.compere = self.data.hostMic;
    // 更新状态
    [self updateStatus];
    // 更新麦位
    [self.collectionView reloadData];
    // 更新未配对列表
    [self updateUnmatchedView];
    // 更新跑马灯
    [self updateScroll];
    // 添加监听
    [self addKVO];
}


#pragma mark - KVO
/// 添加监听
- (void)addKVO {
    __weak typeof(self) weakSelf = self;
    [self.KVOController unobserveAll];
    
    // 监听排名变化
    [self.KVOController observe:self.data keyPath:MWProperty(self.data, updateMatchMakingDatingMic) options:NSKeyValueObservingOptionNew block:^(id  _Nullable observer, QX9_GCRoomModel_MY7 *object, NSDictionary<NSString *,id> * _Nonnull change) {
        // 心动约会环节，更新麦位
        if (weakSelf.data.room.isMatched) {
            [weakSelf.collectionView reloadData];
            [weakSelf updateScroll];
        }
    }];

    // 监听流程变化
    [self.KVOController observe:self.data.room keyPath:MWProperty(self.data.room, matchMakingStatus) options:NSKeyValueObservingOptionNew block:^(id  _Nullable observer, QX9_GCRoomModel_MY7 *object, NSDictionary<NSString *,id> * _Nonnull change) {
        [weakSelf updateStatus];
        [weakSelf updateUnmatchedView];
        [weakSelf updateScroll];
        // 更新麦位
        [weakSelf.collectionView reloadData];
    }];
    
    // 监听上下麦变化，更新按钮
    [self.KVOController observe:self.data.localMember keyPath:MWProperty(self.data.localMember, mic) options:NSKeyValueObservingOptionNew block:^(id  _Nullable observer, QX9_GCRoomModel_MY7 *object, NSDictionary<NSString *,id> * _Nonnull change) {
        [weakSelf updateStatus];
        [weakSelf updateScroll];
    }];
    
    // 监听是否申请中变化，更新按钮
    [self.KVOController observe:self.data.localMember keyPath:MWProperty(self.data.localMember, isOnMicRequest) options:NSKeyValueObservingOptionNew block:^(id  _Nullable observer, QX9_GCRoomModel_MY7 *object, NSDictionary<NSString *,id> * _Nonnull change) {
        [weakSelf updateStatus];
    }];
    
    // 监听未配对列表变化
    [self.KVOController observe:self.data keyPath:MWProperty(self.data, updateUnmatchedMic) options:NSKeyValueObservingOptionNew block:^(id  _Nullable observer, QX9_GCRoomModel_MY7 *object, NSDictionary<NSString *,id> * _Nonnull change) {
        // 更新未配对列表
        [weakSelf updateUnmatchedView];
    }];
    
    // 监听主持人变化，更新按钮
    [self.KVOController observe:self.data.hostMic keyPath:MWProperty(self.data.hostMic, member) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, GCRoomMicModel *object, NSDictionary<NSString *,id> * _Nonnull change) {
        [weakSelf updateStatus];
    }];
}


#pragma mark - 更新UI
/// 更新未配对列表
- (void)updateUnmatchedView {
    if (self.data.room.isMatched && self.data.unmatchedMics.count) {
        [self.unmatchedView attachData:self.data];
        [self.unmatchedView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.right.offset(-25);
            make.width.offset(self.data.unmatchedMics.count*34 + 20);
            make.height.offset(42);
            make.bottom.offset(-51);
        }];
    } else {
        MWRemoveView(_unmatchedView);
    }
}

/// 更新按钮
- (void)updateStatus {
    GCAudioRoomViewModel *data = self.data;
    // 更新流程进度
    self.hostView.step = (int)data.room.matchMakingStatus;
    // 更新按钮
    switch (data.room.matchMakingStatus) {
            
            // 自我介绍、心动选择
        case GCRoomMatchMakingStatusIntroduction:
        case GCRoomMatchMakingStatusMatching: {
            if (data.localMember.isHost) {
                // 主持人，下一环节 + 结束游戏
                [self.operationBtn setTitle:@"下一环节" forState:(UIControlStateNormal)];
                self.operationBtn.userInteractionEnabled = YES;
                [self endBtn];
            } else if (data.localMember.mic) {
                // 已上麦用户，不展示
                MWRemoveView(_operationBtn);
                MWRemoveView(_endBtn);
            } else if (data.localMember.isOnMicRequest) {
                // 上麦申请中
                [self.operationBtn setTitle:@"等待中" forState:(UIControlStateNormal)];
                self.operationBtn.userInteractionEnabled = NO;
                MWRemoveView(_endBtn);
            } else {
                // 未上麦且未申请
                [self.operationBtn setTitle:@"参与游戏" forState:(UIControlStateNormal)];
                self.operationBtn.userInteractionEnabled = YES;
                MWRemoveView(_endBtn);
            }
        }
            break;
            
            // 心动公布、心动约会
        case GCRoomMatchMakingStatusMatched:
        case GCRoomMatchMakingStatusDating: {
            if (data.localMember.isHost) {
                // 主持人，结束游戏
                [self endBtn];
            } else {
                // 其他，不展示
                MWRemoveView(_endBtn);
            }
            // 移除操作按钮
            MWRemoveView(_operationBtn);
        }
            break;
            
            // 准备中
        default: {
            if (data.localMember.isHost) {
                // 主持人，开始游戏
                [self.operationBtn setTitle:@"开始游戏" forState:(UIControlStateNormal)];
                self.operationBtn.userInteractionEnabled = YES;
            } else if (data.localMember.mic) {
                // 已上麦用户，不展示
                MWRemoveView(_operationBtn);
            } else if (data.localMember.isOnMicRequest) {
                // 上麦申请中
                [self.operationBtn setTitle:@"等待中" forState:(UIControlStateNormal)];
                self.operationBtn.userInteractionEnabled = NO;
            } else {
                // 未上麦且未申请
                [self.operationBtn setTitle:@"参与游戏" forState:(UIControlStateNormal)];
                self.operationBtn.userInteractionEnabled = YES;
            }
            // 移除结束按钮
            MWRemoveView(_endBtn);
        }
            break;
    }
    
    // 更新按钮布局
    CGFloat btn_W = 98.0;
    CGFloat btn_H = 30.0;
    [_endBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
        
        make.centerX.offset(_operationBtn ? btn_W/2 + 8 : 0);
        make.bottom.offset(-12);
        make.width.offset(btn_W);
        make.height.offset(btn_H);
    }];
    [_operationBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
        
        make.centerX.offset(_endBtn ? -(btn_W/2 + 8) : 0);
        make.bottom.offset(-12);
        make.width.offset(btn_W);
        make.height.offset(btn_H);
    }];
}

/// 更新跑马灯文字
- (void)updateScroll {
    // 不是心动约会环节，不展示
    if (!self.data.room.isMatched) {
        MWRemoveView(_scrollLabel);
        return;
    }
    // 不在相亲位，展示第一名的位置
    if (!self.data.localMember.mic || self.data.localMember.isHost) {
        [self.scrollLabel startScroll];
        CGFloat item_W = (int)((Screen_W-GCScaleFloat(79))/2.0);
        CGFloat centerX = GCScaleFloat(20) + item_W/2;
        CGFloat x = centerX - self.scrollLabel.width/2;
        [self.scrollLabel mas_remakeConstraints:^(MASConstraintMaker *make) {
            
            make.left.offset(x);
            make.top.offset(22);
            make.width.offset(135);
            make.height.offset(33);
        }];
        return;
    }
    // 如果已配对成功，展示在自己的位置
    if (self.data.localMember.mic.datingMicModel) {
        [self.scrollLabel startScroll];
        int index = (int)[self.data.matchMakingMics indexOfObject:self.data.localMember.mic.datingMicModel];
        CGFloat item_W = (int)((Screen_W-GCScaleFloat(79))/2.0);
        CGFloat centerX = GCScaleFloat(20) + item_W/2;
        CGFloat top = 22;
        switch (index) {
            case 1:
                centerX = Screen_W - GCScaleFloat(20) - item_W/2;
                break;
                
            case 2:
                top += (14 + 79);
                break;
            case 3:
                centerX = Screen_W - GCScaleFloat(20) - item_W/2;
                top += (14 + 79);
                break;
            default:
                break;
        }
        CGFloat x = centerX - self.scrollLabel.width/2;
        [self.scrollLabel mas_remakeConstraints:^(MASConstraintMaker *make) {
            
            make.left.offset(x);
            make.top.offset(top);
            make.width.offset(135);
            make.height.offset(33);
        }];
        return;
    }
    // 其他情况，不展示
    MWRemoveView(_scrollLabel);
}


#pragma mark - 事件
/// 点击流程按钮
- (void)operationBtnAction {
    if ([self.delegate respondsToSelector:@selector(operationActionOnMatchMakingMicView:)]) {
        [self.delegate operationActionOnMatchMakingMicView:self];
    }
}

/// 点击结束游戏
- (void)endBtnAction {
    if ([self.delegate respondsToSelector:@selector(endActionOnMatchMakingMicView:)]) {
        [self.delegate endActionOnMatchMakingMicView:self];
    }
}

/// 点击问号按钮
- (void)questAction {
    if ([self.delegate respondsToSelector:@selector(questionActionOnMatchMakingMicView:)]) {
        [self.delegate questionActionOnMatchMakingMicView:self];
    }
}


#pragma mark - GCRoomMatchMakingMicCollectionViewCellDelegate 点击麦位
/// 点击麦位用户
- (void)cell:(QX9_GCRoomMatchMakingMicCollectionViewCell_MY7 *)cell didSelectedItemOnMic:(GCRoomMicModel *)mic {
    if ([self.delegate respondsToSelector:@selector(matchMakingMicView:didSelectedItemOnMic:)]) {
        [self.delegate matchMakingMicView:self didSelectedItemOnMic:mic];
    }
}

/// 点击选择按钮
- (void)cell:(QX9_GCRoomMatchMakingMicCollectionViewCell_MY7 *)cell didSelectedMatchBtnToMic:(GCRoomMicModel *)mic {
    if ([self.delegate respondsToSelector:@selector(matchMakingMicView:didSelectedMatchBtnToMic:)]) {
        [self.delegate matchMakingMicView:self didSelectedMatchBtnToMic:mic];
    }
}



#pragma mark - GCCompereViewDelegate
- (void)compereView:(QX9_GCCompereView_MY7 *)compereView didSelectCompereAvatar:(GCUserModel *)compere {
    if ([self.delegate respondsToSelector:@selector(matchMakingMicView:didSelectedHost:)]) {
        [self.delegate matchMakingMicView:self didSelectedHost:compere];
    }
}


#pragma mark - GCRoomUnmatchedMicViewDelegate
/// 点击未配对麦位
- (void)micView:(QX9_GCRoomUnmatchedMicView_MY7 *)micView didSelectedItemAtIndex:(NSInteger)index {
    if ([self.delegate respondsToSelector:@selector(matchMakingMicView:didSelectedUnmatchedMicAtIndex:)]) {
        [self.delegate matchMakingMicView:self didSelectedUnmatchedMicAtIndex:index];
    }
}


#pragma mark - MWScrollLabelDelegate
- (NSInteger)numberOfItemsInScrollLabel:(MWScrollLabel *)scrollLabel {
    return 1;
}

- (MWScrollLabelItem *)scrollLabel:(MWScrollLabel *)scrollLabel itemForScrollAtIndex:(NSInteger)index {
    if (!_scrollLabelItem) {
        _scrollLabelItem = MWScrollLabelItem.new;
    }
    if (!self.data.localMember.mic || self.data.localMember.isHost) {
        // 如果不在相亲位上，展示第一名的位置
        _scrollLabelItem.text = self.data.matchMakingMics.firstObject.displayBubbleHeart;
    } else {
        // 如果已配对成功，展示在自己的位置
        _scrollLabelItem.text = self.data.localMember.mic.datingMicModel.displayBubbleHeart;
    }
    return _scrollLabelItem;
}

@end
