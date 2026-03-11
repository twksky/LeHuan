//
//  GCRedPacketReceiveInfoView.m
//  GCGift
//
//  Created by xqh on 2022/3/2.
//

#import "QX9_GCRedPacketReceiveInfoView_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCRedPacketReceiveInfoCell_MY7.h"

@interface QX9_GCRedPacketReceiveInfoView_MY7 ()<UIGestureRecognizerDelegate,UITableViewDelegate,UITableViewDataSource>

@property (nonatomic, strong) UIView *containView;

@property (nonatomic, strong) UIImageView *avatarImgV;

@property (nonatomic, strong) UILabel *nickName;

///金币数视图
@property (nonatomic, strong) UIView *goldView;
///金币数
@property (nonatomic, strong) UILabel *goldLab;

@property (nonatomic, strong) UITableView *tableView;


@property (nonatomic, strong) GCRedPacketInfo *packetInfo;
@end

@implementation QX9_GCRedPacketReceiveInfoView_MY7

- (instancetype)initWithFrame:(CGRect)frame withInfo:(GCRedPacketInfo *)packetInfo
{
    self = [super initWithFrame:frame];
    if (self) {
        _packetInfo = packetInfo;
        [self configSubviewsWithInfo:packetInfo];
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapBgAction:)];
        [self addGestureRecognizer:tap];
    }
    return self;
}

- (void)configSubviewsWithInfo:(GCRedPacketInfo *)info {
    
    self.containView = [[UIView alloc] initWithFrame:CGRectMake(0, Screen_H, Screen_W, 420 + 72.0/2.0)];
    self.containView.backgroundColor = [UIColor clearColor];
    [self addSubview:self.containView];
    
    
    UIView *bgView = [[UIView alloc] initWithFrame:CGRectMake(0, 72.0/2.0, Screen_W, 420)];
    bgView.backgroundColor = UIColor.whiteColor;
    [bgView roundCornerRadius:@[@16,@0,@0,@16]];
    [self.containView addSubview:bgView];
    
    UIImageView *imgV = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 130)];
    imgV.image = [GCGiftModuleService imageNamed:@"gift_recivers_top"];
    [bgView addSubview:imgV];
    
    self.avatarImgV = [UIImageView new];
    [self.avatarImgV roundCornerRadius:72.0/2.0 borderWidth:0 borderColor:nil];
    [self.avatarImgV sd_setImageWithURL:[NSURL URLWithString:info.redPacket.sender.avatar]];
    self.avatarImgV.contentMode = UIViewContentModeScaleAspectFill;
    self.avatarImgV.userInteractionEnabled = YES;
    [self.containView addSubview:self.avatarImgV];
    UIGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(showUserInfo:)];
    [self.avatarImgV addGestureRecognizer:tap];
    
    [self.avatarImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.offset(0);
        make.centerY.equalTo(bgView.mas_top);
        make.height.width.mas_equalTo(72);
    }];

    
    self.nickName = [UILabel new];
    self.nickName.font = GCFont_Regular(14);
    self.nickName.textColor = [UIColor whiteColor];
    self.nickName.text = info.redPacket.sender.disPlayName;

    self.nickName.textAlignment = NSTextAlignmentCenter;
    [bgView addSubview:self.nickName];
    
    [self.nickName mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.avatarImgV.mas_bottom).offset(10);
        make.centerX.offset(0);
    }];
    
    if (info.receivedCoinNum > 0) {
        [self goldView];
        self.goldLab.text = [NSString stringWithFormat:@"%lld",info.receivedCoinNum/100];
    }
    
    [bgView addSubview:self.tableView];
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(150);
        make.left.right.bottom.offset(0);
    }];
    [self.tableView registerClass:QX9_GCRedPacketReceiveInfoCell_MY7.class forCellReuseIdentifier:@"GCRedPacketReceiveInfoCell"];
}

- (void)loadData {
    if (GCModuleService.serverTimestamp - self.packetInfo.redPacket.expireTime > 0 || self.packetInfo.receivers.count == self.packetInfo.redPacket.totalNum) {
        NSSortDescriptor *sort = [NSSortDescriptor sortDescriptorWithKey:@"coinNum" ascending:NO];
        NSMutableArray *sortArray = [[self.packetInfo.receivers sortedArrayUsingDescriptors:@[sort]] mutableCopy];
        GCRedPacketReciver *lucker = sortArray[0];
        
        NSMutableArray *array = self.packetInfo.receivers.mutableCopy;
        [array enumerateObjectsUsingBlock:^(GCRedPacketReciver *  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            if (obj.coinNum >= lucker.coinNum) {
                obj.luck = YES;
            }
        }];
        self.packetInfo.receivers = array.copy;
    }
    
    [self.tableView reloadData];

}

#pragma mark - tableview

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.packetInfo.receivers.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    QX9_GCRedPacketReceiveInfoCell_MY7 *cell = [self.tableView dequeueReusableCellWithIdentifier:@"GCRedPacketReceiveInfoCell"];
    if (!cell) {
        cell = [[QX9_GCRedPacketReceiveInfoCell_MY7 alloc] initWithStyle:(UITableViewCellStyleSubtitle) reuseIdentifier:@"GCRedPacketReceiveInfoCell"];
    }
    GCRedPacketReciver *model = self.packetInfo.receivers[indexPath.row];
    [cell attachData:model];
    
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 54.0;
}


- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    UIView *head = [[UIView alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 32)];
    head.backgroundColor = GCColorFromString(@"#DBDBDD");
    
    UILabel *lab = [[UILabel alloc] initWithFrame:CGRectMake(14, 8, Screen_W, 16)];
    lab.text = [NSString stringWithFormat:@"已领取%lld/%lld，共%lld/%lld金币",self.packetInfo.redPacket.totalNum -self.packetInfo.redPacket.leftNum,self.packetInfo.redPacket.totalNum,(self.packetInfo.redPacket.totalCoinNum - self.packetInfo.redPacket.leftCoinNum)/100 ,self.packetInfo.redPacket.totalCoinNum/100];
    lab.textColor = GCColor_Text1;
    lab.font = GCFont_Regular(12);
    [head addSubview:lab];
    
    return head;
    
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 32;
}

#pragma mark - gesture
- (void)tapBgAction:(UITapGestureRecognizer *)tapGes {
    CGPoint tapPoint = [tapGes locationInView:self];
    if (!CGRectContainsPoint(self.containView.frame, tapPoint)) {
        [self hide];
    }
}



#pragma mark -


- (void)hide {
    [[UIApplication sharedApplication].keyWindow endEditing:YES];
    [UIView animateWithDuration:0.15
                          delay:0.0
                        options:UIViewAnimationOptionCurveEaseOut
                     animations:^{
//        self.containView.y = Screen_H;
    } completion:^(BOOL finished) {
        self.hidden = YES;
        [self removeFromSuperview];
    }];
}

- (void)showInView:(UIView *)view {
    if (self.isHidden) {
        self.hidden = NO;
        [view bringSubviewToFront:self];
    } else {
        [view addSubview:self];
        [view bringSubviewToFront:self];
    }
    float h = self.containView.height;
    [UIView animateWithDuration:0.15
                          delay:0.0
                        options:UIViewAnimationOptionCurveEaseOut
                     animations:^{
        self.containView.y -= h;
    } completion:^(BOOL finished) {

    }];
}

+ (void)showPacketInfoView:(GCRedPacketInfo *)packetInfo inView:(UIView *)view {
    QX9_GCRedPacketReceiveInfoView_MY7 *v = [[QX9_GCRedPacketReceiveInfoView_MY7 alloc] initWithFrame:view.bounds withInfo:packetInfo];
    [v showInView:view];
    [v loadData];

}

- (void)showUserInfo:(UIGestureRecognizer *)ges {
    GCUserModel *user = self.packetInfo.redPacket.sender;
    UIViewController *vc = [GCMineModuleService getUserInfoViewController:user.userId withFromType:GCUserDetailFromTypeNone];
    [self.viewController.navigationController pushViewController:vc animated:YES];
}

#pragma mark -

- (UIView *)goldView {
    if (!_goldView) {
        _goldView = UIView.new;
        [self.containView addSubview:_goldView];
        [_goldView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.offset(0);
            make.top.equalTo(self.nickName.mas_bottom).offset(9);
        }];
        
        [_goldView addSubview:self.goldLab];
        
        UIImageView *icon = [UIImageView new];
        icon.image = [GCIMModuleService imageNamed:@"im_chat_redpacket_gold_heart"];
        [_goldView addSubview:icon];
        
        [_goldLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.bottom.right.offset(0);
        }];
        
        [icon mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.equalTo(_goldLab.mas_left).offset(-6);
            make.bottom.offset(-9);
            make.left.offset(0);
            make.width.height.mas_equalTo(16);
        }];
    }
    return _goldView;
}

- (UILabel *)goldLab {
    if (!_goldLab) {
        _goldLab = [UILabel new];
        _goldLab.font = GCFont_GilroyBold(40);
        _goldLab.textColor = UIColor.whiteColor;
    }
    return _goldLab;
}

- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
        _tableView.separatorColor = GCColor_Line;
        _tableView.delegate = self;
        _tableView.dataSource = self;
        _tableView.sectionHeaderHeight = 0.001;
        _tableView.sectionFooterHeight = 0.001;
        _tableView.showsVerticalScrollIndicator = NO;
        _tableView.tableFooterView = [UIView new];

        if (@available(iOS 11.0, *)) {
            _tableView.estimatedRowHeight = 0;
            _tableView.estimatedSectionHeaderHeight = 0;
            _tableView.estimatedSectionFooterHeight = 0;
            _tableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
            if (@available(iOS 15.0, *)) {
                _tableView.sectionHeaderTopPadding = 0;
            }
        }
    }
    return _tableView;
}


@end
