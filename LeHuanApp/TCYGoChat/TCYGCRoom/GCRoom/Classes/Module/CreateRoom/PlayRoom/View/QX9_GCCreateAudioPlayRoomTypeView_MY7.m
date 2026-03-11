//
//  GCCreateAudioPlayRoomTypeView.m
//  AFBrowser-AFBrowser
//
//  Created by pst on 2022/6/21.
//

#import "QX9_GCCreateAudioPlayRoomTypeView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import "QX9_GCCreateAudioPlayRoomTypeImteView_MY7.h"
@interface QX9_GCCreateAudioPlayRoomTypeView_MY7()
/* 标题 */
@property(nonatomic,strong)UILabel *titLab;
/* 拍拍 */
@property(nonatomic,strong)QX9_GCCreateAudioPlayRoomTypeImteView_MY7 *paiView;
/* 相亲 */
@property(nonatomic,strong)QX9_GCCreateAudioPlayRoomTypeImteView_MY7 *matchView;
@end

@implementation QX9_GCCreateAudioPlayRoomTypeView_MY7

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubview];
    }
    return self;
}

#pragma mark - data
-(void)setModel:(QX9_GCCreateAudioPlayRoomCustomModel_MY7 *)model{
    _model = model;
    [self reloadUI];
}

#pragma mark - UI

-(void)configSubview{
    // 标题
    [self addSubview:self.titLab];
    [self.titLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(20);
        make.right.mas_equalTo(-20);
        make.top.offset(0);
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
}
-(UILabel *)titLab{
    if (!_titLab) {
        _titLab = [UILabel new];
        _titLab.textColor = GCColorFromStringA(@"FFFFFF", 0.4);
        _titLab.font = GCFont_Regular(11);
        _titLab.text = @"房间类型";
    }
    return _titLab;
}
- (QX9_GCCreateAudioPlayRoomTypeImteView_MY7 *)paiView{
    if (!_paiView) {
        _paiView = [[QX9_GCCreateAudioPlayRoomTypeImteView_MY7 alloc] initWithRoomType:GCRoomModeAuction];
        _paiView.userInteractionEnabled = YES;
        UITapGestureRecognizer *singleTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(paiTapAction)];
        [_paiView addGestureRecognizer:singleTap];
    }
    return _paiView;
}
- (QX9_GCCreateAudioPlayRoomTypeImteView_MY7 *)matchView{
    if (!_matchView) {
        _matchView = [[QX9_GCCreateAudioPlayRoomTypeImteView_MY7 alloc] initWithRoomType:GCRoomModeMatchMaking];
        UITapGestureRecognizer *singleTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(matchTapAction)];
        [_matchView addGestureRecognizer:singleTap];
    }
    return _matchView;
}
#pragma mark - event
// 拍拍
-(void)paiTapAction{
    self.model.roomType = GCRoomModeAuction;
    [self reloadUI];
    !self.selectRoomTypeHandler ?: self.selectRoomTypeHandler(self.model.roomType);
}
// 相亲
-(void)matchTapAction{
    self.model.roomType = GCRoomModeMatchMaking;
    [self reloadUI];
    !self.selectRoomTypeHandler ?: self.selectRoomTypeHandler(self.model.roomType);
}

// 刷新选中
-(void)reloadUI{
    switch (self.model.roomType) {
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
