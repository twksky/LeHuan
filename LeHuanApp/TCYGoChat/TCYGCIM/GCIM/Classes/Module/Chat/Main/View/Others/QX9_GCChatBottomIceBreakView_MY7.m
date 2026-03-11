//
//  GCChatBottomIceBreakView.m
//  GCIM
//
//  Created by xqh on 2022/3/15.
//



#import "QX9_GCChatBottomIceBreakView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import "GCApplicationProxy.h"

@interface QX9_GCChatBottomIceBreakView_MY7 ()
@property (nonatomic, strong) UIScrollView *scrollView;

@property (nonatomic, assign) GCConversationType type;
@property (nonatomic, strong) GCConversation *conv;

@end

@implementation QX9_GCChatBottomIceBreakView_MY7

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubviews];
    }
    return self;
}

- (void)configSubviews {
    self.scrollView = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 28)];
    self.scrollView.contentSize = CGSizeMake(Screen_W, 0);
    self.scrollView.showsHorizontalScrollIndicator = NO;
    self.scrollView.showsVerticalScrollIndicator = NO;
    [self addSubview:self.scrollView];
}

- (void)dealloc {
    [NSNotificationCenter.defaultCenter removeObserver:self];
}

- (void)attachWithData:(NSArray *)array needCrop:(BOOL)need {

    if (_scrollView && _scrollView.subviews.count) {
        [_scrollView.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
        _scrollView.contentSize = CGSizeMake(Screen_W, 0);
    }
    for (int i = 0; i < array.count; i ++) {
        NSString *str = array[i];
        UIButton *btn = [UIButton new];
        btn.tag = 1000+i;
        [btn setTitleColor:GCColor_Text3 forState:UIControlStateNormal];
        btn.titleLabel.font = GCFont_Regular(12);
        [btn setImage:[GCIMModuleService imageNamed:@"im_chat_icebreak_icons"] forState:UIControlStateNormal];
        [btn setContentCompressionResistancePriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
        objc_setAssociatedObject(btn, @"strContent", str, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        if (need) {
            NSString *strCrop = str;
            if (strCrop.length > 12) {
                strCrop = [NSString stringWithFormat:@"%@...",[str substringToIndex:12]];
            }
            [btn setTitle:strCrop forState:UIControlStateNormal];
        } else {
            [btn setTitle:str forState:UIControlStateNormal];
        }
        btn.backgroundColor = UIColor.whiteColor;
        [btn roundCornerRadius:14 borderWidth:0 borderColor:nil];
        [btn setContentEdgeInsets:UIEdgeInsetsMake(6, 8, 6, 6)];
        [btn setContentHorizontalAlignment:UIControlContentHorizontalAlignmentLeft];
        [btn addTarget:self action:@selector(sendText:) forControlEvents:UIControlEventTouchUpInside];
        [self.scrollView addSubview:btn];
        if (i==0) {
            [btn mas_makeConstraints:^(MASConstraintMaker *make) {
                make.left.offset(15);
                make.top.offset(0);
                make.height.mas_equalTo(28);
            }];
        } else {
            UIButton *preBtn = [self.scrollView viewWithTag:1000+i-1];
            [btn mas_makeConstraints:^(MASConstraintMaker *make) {
                make.left.equalTo(preBtn.mas_right).offset(10);
                make.top.offset(0);
                make.height.mas_equalTo(28);
                if (i==array.count-1) {
                    make.right.offset(0);
                }
            }];
        }
    }
    [self.scrollView setContentOffset:CGPointMake(0, 0) animated:NO];
}

- (void)sendText:(UIButton *)sender {
    
    NSString *sendStr = objc_getAssociatedObject(sender, @"strContent");
    GCMessageContent *content = [GCMessageContent contentWithText:sendStr];
    content.top = NO;
    GCMessage *message = [GCMessage sendMessageWithConversationType:self.type conversationId:self.conv.conversationId content:content];
    message.source = GCMessageSource_IceBreaker;
    [GCApi.new sendMessage:message progress:nil completion:^(MWResponseModel *response) {
        
        if (response.isSuccess) {
            if (self.conv.isTop == false) {
                int cccc = [[Global_F_TriggerTopDic valueForKey:[NSString stringWithFormat:@"%lld",self.conv.user.userId]] intValue];
                if (cccc == 0) {
                    [Global_F_TriggerTopDic setValue:@(1) forKey:[NSString stringWithFormat:@"%lld",self.conv.user.userId]];
                }else{
                    cccc = cccc+1;
                    [Global_F_TriggerTopDic setValue:@(cccc) forKey:[NSString stringWithFormat:@"%lld",self.conv.user.userId]];
                }
            }
        }
        
        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedChatMessage object:message];
    }];
    
}


- (void)updateData {
    WeakSelf(self);
    [[self.api makeSuccessHandler:^(MWResponseModel *response) {
        NSArray *array = [response.data valueForKey:@"list"];
        NSMutableArray *contentArray = [NSMutableArray new];
        for (NSDictionary *dic in array) {
            [contentArray addObject:[dic valueForKey:@"content"]];
        }
        if (contentArray.count) {
            [weakself attachWithData:contentArray needCrop:NO];
        }
    }] getIceBreakList];
}

- (void)showWithConversationType:(GCConversationType)type conversation:(GCConversation *)conv inView:(UIView *)view{
    for (int i = 0; i<view.subviews.count; i++) {
        UIView *subV = view.subviews[i];
        if ([subV isKindOfClass:UITableView.class]) {
            [view insertSubview:self atIndex:i + 1];
            break;
        }
    }
    self.type = type;
    self.conv = conv;
//    if (MWCache.user.ut == GCUserTypeMember) {
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(updateData) name:GCNotification_CommonExpressionDidChange object:nil];
//    }
    [self updateData];
}

//+ (void)showWithData:(NSArray *)array inView:(UIView *)view originY:(float)y {
//    GCChatBottomIceBreakView *iceView = [[GCChatBottomIceBreakView alloc] initWithFrame:CGRectMake(0, y, Screen_W, 28)];
//    [iceView showInView:view];
//}

@end
