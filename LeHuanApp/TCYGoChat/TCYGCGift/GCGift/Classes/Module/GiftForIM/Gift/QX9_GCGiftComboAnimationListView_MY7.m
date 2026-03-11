//
//  GCGiftComboAnimationListView.m
//  GCGift
//
//  Created by xqh on 2022/3/30.
//

#import "QX9_GCGiftComboAnimationListView_MY7.h"
#import <GCPublic/GCGiftModel.h>

static float kComboAniDura = .2;
static float kComboHideDura = 2.0;

@interface QX9_GCGiftComboAnimationListView_MY7 ()

@property (nonatomic, strong) NSMutableArray *msgArray;

@property (nonatomic, strong) NSMutableArray *itemArray;

///显示最大数量
@property (nonatomic, assign) int maxCount;

@property (nonatomic, assign) int64_t conversationId;

@property (nonatomic, assign) GCConversationType type;

@end

@implementation QX9_GCGiftComboAnimationListView_MY7

- (instancetype)initWithPositionY:(float)y itemMaxCount:(int)count conversationId:(int64_t)conversationId conversationType:(GCConversationType)type {
    CGRect rect = CGRectMake(0, y, Screen_W, count *( 46 + 4));
    _conversationId = conversationId;
    _type = type;
    return  [self initWithFrame:rect itemMaxCount:count];
}


- (instancetype)initWithFrame:(CGRect)frame itemMaxCount:(int)count
{
    self = [super initWithFrame:frame];
    if (self) {
        self.userInteractionEnabled = NO;
//        self.height = count *( 46 + 4);
        _itemArray = [NSMutableArray new];
        _msgArray = [NSMutableArray new];
        _maxCount = count;
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(notificationWithGiftMessage:) name:GCNotification_ReceiveGiftMessageCombo object:nil];
    }
    return self;
}

- (void)notificationWithGiftMessage:(NSNotification *)noti {
    GCMessage *msg = noti.object;
    if (!msg || ![msg isKindOfClass:GCMessage.class]) {
        return;
    }
    if ((msg.conversationId == self.conversationId && msg.conversationType == self.type) || self.conversationId == 0) {
        [self showWithGiftMessage:msg];
    }
}

- (void)showWithGiftMessage:(GCMessage *)msg {

    __block BOOL hasSameItem = NO;
    [self.itemArray enumerateObjectsWithOptions:NSEnumerationReverse usingBlock:^(GCGiftComboAnimationItemView *obj, NSUInteger idx, BOOL * _Nonnull stop) {
        GCGiftMessageContent *objContent = obj.msg.content;
        GCGiftMessageContent *content = msg.content;
//        NSLog(@"obj msg fromid = %lld",obj.msg.fromId);
        if (obj.msg && obj.msg.fromId == msg.fromId && arrayEqual(objContent.ids,content.ids) && objContent.giftModel.gId == content.giftModel.gId) {
            if (objContent.combo != content.combo) {
                [obj updateWithMsg:msg];
            }
            
            hasSameItem = YES;
            *stop = YES;
        }
    }];
    
    [self.msgArray enumerateObjectsWithOptions:NSEnumerationReverse usingBlock:^(GCMessage *obj, NSUInteger idx, BOOL * _Nonnull stop) {
        GCGiftMessageContent *objContent = obj.content;
        GCGiftMessageContent *content = msg.content;
        if (obj.fromId == msg.fromId && arrayEqual(objContent.ids,content.ids) && objContent.giftModel.gId == content.giftModel.gId) {
            hasSameItem = YES;
            [self.msgArray replaceObjectAtIndex:idx withObject:msg];
            *stop = YES;
        }
    }];

    if (hasSameItem) {
        return;
    }
    
    [self.msgArray insertObject:msg atIndex:0];

    [self addItemView];

}

BOOL comboItemAdding = NO;
- (void)addItemView {
    if (!self.msgArray.count) {
        return;
    }
    if (comboItemAdding) {
        return;
    }
    comboItemAdding = YES;
    GCMessage *msg = self.msgArray.lastObject;
    
    GCGiftComboAnimationItemView *addItem;
    for (GCGiftComboAnimationItemView *item in self.itemArray) {
        if (!item.msg) {
            addItem = item;
            break;
        }
    }

    if (!addItem) {
        if (self.itemArray.count < _maxCount) {
            NSInteger nowIdx = self.itemArray.count;
            for (GCGiftComboAnimationItemView *item in self.itemArray.reverseObjectEnumerator) {
                if (nowIdx <= item.idx) {
                    nowIdx = item.idx-1;
                    continue;
                }
            }
            addItem = [[GCGiftComboAnimationItemView alloc] initWithFrame:CGRectMake(9, nowIdx *( 46 + 4), Screen_W - 9, 46) msg:msg];
            addItem.idx = nowIdx;
            [self.itemArray insertObject:addItem atIndex:nowIdx];
        } else {
            NSSortDescriptor *rank = [NSSortDescriptor sortDescriptorWithKey:@"updateTime" ascending:YES];
            //数据重新按照rank字段的值进行升序排列
            NSArray *sortArray = [[self.itemArray sortedArrayUsingDescriptors:@[rank]] mutableCopy];
            addItem = sortArray[0];
            [addItem hide];
            comboItemAdding = NO;
            return;
        }
    }
    if (addItem) {
        [addItem updateWithMsg:msg];
        [self.msgArray removeLastObject];
        WeakSelf(self);
        [addItem showInView:self complete:^(BOOL isSuccess, GCGiftComboAnimationItemView *itemView) {
            [weakself addItemView];
        }];
    }
    
    comboItemAdding = NO;

}

BOOL arrayEqual(NSArray *array1 ,NSArray *array2) {

    NSMutableSet *set1 = [NSMutableSet setWithArray:array1];
    NSMutableSet *set2 = [NSMutableSet setWithArray:array2];
    
    [set1 intersectSet:set2];  //取交集后 set1中为1
    
    if (set1.count < array1.count) {
//        NSLog(@"两者不相等,说明arr1包含有arr2没有的数据");
        return NO;
    }else if(set1.count == array1.count){
        if (set1.count == array2.count) {
//            NSLog(@"array2 == array1 数组相等");
            return YES;
        }else{
//            NSLog(@"arr2大于arr1的数据");
            return NO;
        }
    }else{
//        NSLog(@"交集count > arr1的count，算法出错了了了了");
        return NO;
    }
}

@end


#pragma mark - GCGiftComboAnimationItemView

@interface GCGiftComboAnimationItemView ()

///内容背景
@property (nonatomic, strong) UIImageView *containView;
///头像
@property (nonatomic, strong) UIImageView *avatarImgV;
///昵称
@property (nonatomic, strong) UILabel *nameLab;
///赠送 + 接受者昵称s
@property (nonatomic, strong) UILabel *deslab;
///礼物图标
@property (nonatomic, strong) UIImageView *giftImgV;
///礼物数量 >1显示
@property (nonatomic, strong) UIButton *giftCountBtn;
///尾部阴影
@property (nonatomic, strong) UIImageView *shadowImgV;
///连击数
@property (nonatomic, strong) UILabel *comboLab;

@property (nonatomic, copy) void(^handleComplete)(BOOL isSucess,GCGiftComboAnimationItemView *itemView);

@end

@implementation GCGiftComboAnimationItemView

- (instancetype)initWithFrame:(CGRect)frame msg:(GCMessage *)msg
{
    self = [super initWithFrame:frame];
    if (self) {
        self.userInteractionEnabled = NO;
        _msg = msg;
        [self configSubviews];
    }
    return self;
}


- (void)configSubviews {
    
    self.containView = [[UIImageView alloc] initWithFrame:CGRectMake(10, 5, 160, 36)];
    self.containView.image = [GCGiftModuleService imageNamed:@"gift_combo_item_bg"];
    [self addSubview:self.containView];
    
    self.shadowImgV = [[UIImageView alloc] initWithFrame:CGRectMake(5, 0, 210, 46)];
    self.shadowImgV.image = [GCGiftModuleService imageNamed:@"gift_combo_item_shadow"];
    [self insertSubview:self.shadowImgV atIndex:0];
    
    self.avatarImgV = [[UIImageView alloc] initWithFrame:CGRectMake(3, 3, 30, 30)];
    self.avatarImgV.contentMode = UIViewContentModeScaleAspectFill;
    [self.avatarImgV roundCornerRadius:15 borderWidth:0 borderColor:nil];
    [self.containView addSubview:self.avatarImgV];
    
    self.nameLab = [UILabel new];
    self.nameLab.textColor = UIColor.whiteColor;
    self.nameLab.font = GCFont_Semibold(12);
    [self.containView addSubview:self.nameLab];
    
    
    self.deslab = [UILabel new];
    self.deslab.textColor = [UIColor.whiteColor colorWithAlphaComponent:.7];
    self.deslab.font = GCFont_Regular(10);
    [self.containView addSubview:self.deslab];

    self.giftImgV = [UIImageView new];
    [self addSubview:self.giftImgV];
    
    
    [self.giftImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self.containView.mas_right).offset(2);
        make.centerY.equalTo(self.containView.mas_centerY);
        make.width.height.mas_equalTo(42);
    }];
    
    [self.nameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.avatarImgV.mas_right).offset(5);
        make.top.offset(3);
        make.height.mas_equalTo(16);
        make.right.equalTo(self.giftImgV.mas_left);
    }];
    
    [self.deslab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.nameLab.mas_left);
        make.top.equalTo(self.nameLab.mas_bottom);
        make.right.equalTo(self.giftImgV.mas_left);
        make.height.mas_equalTo(14);
    }];
    
    [self configMsgUI:self.msg];
}

- (void)configMsgUI:(GCMessage *)msg {
    if (!msg) {
        return;
    }
    GCGiftMessageContent *content = msg.content;
    GCGiftModel *giftModel = [GCGiftModel yy_modelWithJSON:content.gift];
    GCGiftModel *realGift =  giftModel.type == GCGiftTypeBindBox ? giftModel.realGift : giftModel;
    
    NSMutableString *mStr = [[NSMutableString alloc] init];
    if (msg.conversationType == GCConversationTypeAudioRoom ||
        msg.conversationType == GCConversationTypePlayAudioRoom) {
        if (content.micUsers.count == 1) {
            GCGiftMicUser *micUser = content.micUsers[0];
            realGift = micUser.gift;
        } else {
            realGift = giftModel;
        }
        NSInteger idx = content.micUsers.count;
        for (GCGiftMicUser *micUser in content.micUsers) {
            idx --;
            if (micUser.nickname.length) {
                [mStr appendString:micUser.nickname];
                if (idx > 0) {
                    [mStr appendString:@"、"];
                }
            }
        }
    } else {
        NSInteger idx = content.inIdsUsers.count;
        for (GCUserModel *user in content.inIdsUsers) {
            idx --;
            if (user.disPlayName.length) {
                [mStr appendString:user.disPlayName];
                if (idx > 0) {
                    [mStr appendString:@"、"];
                }
            }
        }
    }
    
    self.deslab.text = [NSString stringWithFormat:@"赠送 %@",mStr.copy];

    [self.avatarImgV sd_setImageWithURL:[NSURL URLWithString:[msg.sender.avatar gc_imageUrlWithQuality:40]]];
    self.nameLab.text = msg.sender.disPlayName;
    [self.giftImgV sd_setImageWithURL:[NSURL URLWithString:[realGift.staticSrc gc_imageUrlWithQuality:40]]];
    self.comboLab.text = @(content.combo).stringValue;
    if (content.num > 1) {
        [self.giftCountBtn setTitle:@(content.num).stringValue forState:UIControlStateNormal];
        [self bringSubviewToFront:self.giftCountBtn];
    }
    if (_giftCountBtn) {
        self.giftCountBtn.alpha = 0.0;
    }


    self.containView.transform = CGAffineTransformMakeTranslation(-Screen_W, 0);
    self.shadowImgV.hidden = YES;
    self.comboLab.hidden = YES;

}

- (void)updateWithMsg:(GCMessage *)msg {

    if (_msg && _msg.fromId == msg.fromId) {
        [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(hide) object:nil];
        [self performSelector:@selector(hide) withObject:nil afterDelay:kComboHideDura];
        _msg = msg;
        [self updateComboLab];
        return;
    }
    _msg = msg;
    [self configMsgUI:msg];
//    NSLog(@" ----- 0000 update :%ld  -%@",self.idx,self.msg);

}

- (void)updateComboLab {
    GCGiftMessageContent *content = self.msg.content;
    if (content.combo <= 1) {
        self.comboLab.hidden = YES;
        self.shadowImgV.hidden = YES;
        return;
    }
    self.comboLab.hidden = NO;
    //animation
    [self.comboLab.layer removeAllAnimations];
    
    self.comboLab.text = @(content.combo).stringValue;
    WeakSelf(self);
    [UIView animateWithDuration:kComboAniDura animations:^{
        weakself.shadowImgV.hidden = NO;
        weakself.comboLab.transform = CGAffineTransformMakeScale(1.8, 1.8);
    } completion:^(BOOL finished) {
        [UIView animateWithDuration:kComboAniDura/4 animations:^{
            weakself.comboLab.transform = CGAffineTransformIdentity;
        }];
    }];
}

- (void)showInView:(UIView *)view complete:(void (^)(BOOL, GCGiftComboAnimationItemView *))complete {
    if (complete) self.handleComplete = complete;
    if (!self.superview) {
        [view addSubview:self];
    }

    self.alpha = 1.0;
    self.hidden = NO;
//    NSLog(@" ----- 0000 show :%ld  -%@",self.idx,self.msg);

    [self giftImgVAnimation];
    
    WeakSelf(self);
    [UIView animateWithDuration:kComboAniDura delay:0.0 options:UIViewAnimationOptionCurveEaseOut animations:^{
        weakself.containView.transform = CGAffineTransformIdentity;

    } completion:^(BOOL finished) {
        [UIView animateWithDuration:kComboAniDura delay:kComboAniDura options:UIViewAnimationOptionCurveEaseInOut animations:^{
        } completion:^(BOOL finished) {
            [weakself updateComboLab];
        }];
    }];

    [self performSelector:@selector(hide) withObject:nil afterDelay:kComboHideDura];

}

- (void)giftCountShow {
    GCGiftMessageContent *content = self.msg.content;
    if (content.num > 1) {
        self.giftCountBtn.alpha = 1.0;
    } else {
        if (_giftCountBtn) {
            _giftCountBtn.alpha = 0.0;
        }
    }
}

- (void)giftImgVAnimation {
    CGAffineTransform ro1 = CGAffineTransformMakeRotation(0/M_PI_2);
    CGAffineTransform tr1 = CGAffineTransformMakeTranslation(-Screen_W, 0);
    CGAffineTransform concat1 = CGAffineTransformConcat(ro1, tr1);
    self.giftImgV.transform = concat1;
        
    WeakSelf(self);
    [UIView animateWithDuration:kComboAniDura delay:0.0 options:UIViewAnimationOptionCurveEaseOut animations:^{
        CGAffineTransform giftRotation = CGAffineTransformMakeRotation(-30.0/M_PI_2);
        CGAffineTransform giftTranslation = CGAffineTransformMakeTranslation(0, 0);
        CGAffineTransform transformConcat = CGAffineTransformConcat(giftTranslation, giftRotation);
        weakself.giftImgV.transform = transformConcat;

    } completion:^(BOOL finished) {
        [UIView animateWithDuration:kComboAniDura/2 animations:^{
            CGAffineTransform giftRotation = CGAffineTransformMakeRotation(30.0/M_PI_2);
            CGAffineTransform giftTranslation = CGAffineTransformMakeTranslation(0, 0);
            CGAffineTransform transformConcat = CGAffineTransformConcat(giftTranslation, giftRotation);
            weakself.giftImgV.transform = transformConcat;

        } completion:^(BOOL finished) {
            weakself.giftImgV.transform = CGAffineTransformIdentity;
            [weakself giftCountShow];
        }];
    }];
}

- (void)hide {
    WeakSelf(self);
    [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(hide) object:nil];

    [UIView animateWithDuration:.1 delay:0.0 options:UIViewAnimationOptionCurveEaseInOut animations:^{
        weakself.alpha = 0.0;
    } completion:^(BOOL finished) {
        weakself.hidden = YES;
        weakself.msg = nil;
//        NSLog(@" ----- 0000 hide :%ld",self.idx);
        if (weakself.handleComplete) weakself.handleComplete(YES,weakself);
    }];
}

#pragma mark - lazy


- (UIButton *)giftCountBtn {
    if (!_giftCountBtn) {
        _giftCountBtn = [UIButton new];
        _giftCountBtn.userInteractionEnabled = NO;
        _giftCountBtn.contentEdgeInsets = UIEdgeInsetsMake(0, 2, 0, 2);
        _giftCountBtn.backgroundColor = UIColor.whiteColor;
        [_giftCountBtn setTitleColor:GCColorFromString(@"#FF6E92") forState:UIControlStateNormal];
        _giftCountBtn.titleLabel.font = GCFont_GilroyBold(7);
        [_giftCountBtn roundCornerRadius:4 borderWidth:0 borderColor:nil];
        [self addSubview:_giftCountBtn];
        _giftCountBtn.alpha = 0.0;
        [_giftCountBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.giftImgV.mas_left);
            make.height.mas_equalTo(8);
            make.bottom.equalTo(self.giftImgV.mas_bottom).offset(-8);
        }];
    }
    return _giftCountBtn;
}

- (UILabel *)comboLab {
    if (!_comboLab) {
        _comboLab = [UILabel new];
        _comboLab.font = GCFont_GilroyExtraBoldItalic(22);
        _comboLab.textColor = UIColor.whiteColor;
        [self addSubview:_comboLab];
        
        UILabel *lab = [UILabel new];
        lab.font = GCFont_GilroyExtraBoldItalic(20);
        lab.textColor = UIColor.whiteColor;
        lab.text = @"×";
        [_comboLab addSubview:lab];

        [_comboLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.containView.mas_right).offset(13);
            make.centerY.equalTo(self.containView.mas_centerY);
            make.height.mas_equalTo(30);
        }];
        
        [lab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.equalTo(_comboLab.mas_left);
            make.bottom.equalTo(_comboLab.mas_bottom);
            make.width.mas_equalTo(11);
            make.height.mas_equalTo(22);
        }];
    }
    return _comboLab;
}

- (NSInteger)updateTime {
    return self.msg.timestamp;
}

@end
