//
//  GCAudioPlayRoomInfoStyleView.m
//  GCRoom
//
//  Created by pst on 2022/6/22.
//

#import "QX9_GCAudioPlayRoomInfoStyleView_MY7.h"
#import "QX9_GCAudioPlayRoomInfoStyleItemView_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCAudioPlayRoomInfoStyleView_MY7()
/* 标题 */
@property(nonatomic,strong)UILabel *titLab;
/* 拍拍 */
@property(nonatomic,strong)QX9_GCAudioPlayRoomInfoStyleItemView_MY7 *paiView;
/* 相亲 */
@property(nonatomic,strong)QX9_GCAudioPlayRoomInfoStyleItemView_MY7 *matchView;
/* 确认 */
@property(nonatomic,strong)UIButton *sureBtn;
@end
@implementation QX9_GCAudioPlayRoomInfoStyleView_MY7

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubview];
    }
    return self;
}

#pragma mark - data
-(void)setSelectRoomMode:(GCRoomMode)selectRoomMode{
    _selectRoomMode = selectRoomMode;
    [self reloadUI];
}

#pragma mark - UI

-(void)configSubview{
    // 标题
    [self addSubview:self.titLab];
    [self.titLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(16);
        make.right.mas_equalTo(-16);
        make.top.offset(14);
        make.height.mas_equalTo(22);
    }];
    // 拍拍
    [self addSubview:self.paiView];
    [self.paiView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(16);
        make.width.mas_equalTo(107);
        make.height.mas_equalTo(100);
        make.top.equalTo(self.titLab.mas_bottom).mas_offset(4);
    }];
    // 相亲
    [self addSubview:self.matchView];
    [self.matchView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.paiView.mas_right).mas_offset(10);
        make.width.mas_equalTo(107);
        make.height.mas_equalTo(100);
        make.top.equalTo(self.titLab.mas_bottom).mas_offset(4);
    }];
    // 确认
    [self addSubview:self.sureBtn];
    [_sureBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(12);
        make.right.mas_equalTo(-12);
        make.top.mas_equalTo(self.paiView.mas_bottom).mas_offset(22);
        make.height.mas_equalTo(44);
    }];
}
-(UILabel *)titLab{
    if (!_titLab) {
        _titLab = [UILabel new];
        _titLab.textColor = GCColor_Text4;
        _titLab.font = GCFont_Regular(11);
        _titLab.text = @"房间类型";
    }
    return _titLab;
}
- (QX9_GCAudioPlayRoomInfoStyleItemView_MY7 *)paiView{
    if (!_paiView) {
        _paiView = [[QX9_GCAudioPlayRoomInfoStyleItemView_MY7 alloc] initWithRoomType:GCRoomModeAuction];
        _paiView.userInteractionEnabled = YES;
        UITapGestureRecognizer *singleTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(paiTapAction)];
        [_paiView addGestureRecognizer:singleTap];
    }
    return _paiView;
}
- (QX9_GCAudioPlayRoomInfoStyleItemView_MY7 *)matchView{
    if (!_matchView) {
        _matchView = [[QX9_GCAudioPlayRoomInfoStyleItemView_MY7 alloc] initWithRoomType:GCRoomModeMatchMaking];
        UITapGestureRecognizer *singleTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(matchTapAction)];
        [_matchView addGestureRecognizer:singleTap];
    }
    return _matchView;
}
-(UIButton *)sureBtn{
    if (!_sureBtn) {
        _sureBtn = [UIButton new];
        [_sureBtn setTitle:@"确定" forState:UIControlStateNormal];
        [_sureBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        [_sureBtn setBackgroundColor:GCColor_Main];
        _sureBtn.titleLabel.font = GCFont_Regular(16);
        GCViewRadius(_sureBtn, 10);
        [_sureBtn addTarget:self action:@selector(sureClicked:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _sureBtn;
}
#pragma mark - event
// 拍拍
-(void)paiTapAction{
    self.selectRoomMode = GCRoomModeAuction;
    [self reloadUI];
    if ([self.delegate respondsToSelector:@selector(selectStyleWithSelectRoomMode:)]) {
        [self.delegate selectStyleWithSelectRoomMode:self.selectRoomMode];
    }
}
// 相亲
-(void)matchTapAction{
    self.selectRoomMode = GCRoomModeMatchMaking;
    [self reloadUI];
    if ([self.delegate respondsToSelector:@selector(selectStyleWithSelectRoomMode:)]) {
        [self.delegate selectStyleWithSelectRoomMode:self.selectRoomMode];
    }
}
// 确定
-(void)sureClicked:(UIButton *)button{
    if ([self.delegate respondsToSelector:@selector(didSureClickedWithSelectRoomMode:)]) {
        [self.delegate didSureClickedWithSelectRoomMode:self.selectRoomMode];
    }
}

// 刷新选中
-(void)reloadUI{
    switch (self.selectRoomMode) {
        case GCRoomModeAuction:
        {
            self.paiView.isSelectStatus = YES;
            self.matchView.isSelectStatus = NO;
        }
            break;
        case GCRoomModeMatchMaking:
        {
            self.paiView.isSelectStatus = NO;
            self.matchView.isSelectStatus = YES;
        }
            break;
            
        default:
            break;
    }
}

@end
