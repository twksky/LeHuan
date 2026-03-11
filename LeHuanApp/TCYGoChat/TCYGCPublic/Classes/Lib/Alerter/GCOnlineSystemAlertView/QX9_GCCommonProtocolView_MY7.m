//
//  QX9_GCCommonProtocolView_MY7.m
//  GCPublic
//
//  Created by Apple on 2023/5/12.
//

#import "QX9_GCCommonProtocolView_MY7.h"
#import <GCPublic/GCPublic.h>
#import "MWCache+MemoryAndDisk.h"

@interface QX9_GCCommonProtocolView_MY7 ()

@property (nonatomic, strong)UIView *container;
@property (nonatomic, strong)UILabel *titleLb;
@property (nonatomic, strong)UITextView *contentTxt;
@property (nonatomic, strong)UIButton *enterBtn;

@property (nonatomic, copy)NSString *title;
@property (nonatomic, copy)NSString *msg;

@property (nonatomic ,strong)UILabel *protocolLab;
@property (nonatomic,strong)UIButton *protocolBtn;

//是否隐藏同意用户协议
@property (nonatomic, assign)BOOL showAgreeProtocol;;


@end

@implementation QX9_GCCommonProtocolView_MY7

- (void)dealloc
{
    GCLog(@"QX9_GCCommonProtocolView_MY7 dealloc");
   
}


- (instancetype)initWithTitle:(NSString *)title
                          msg:(NSString *)msg
                    showAgree:(BOOL)showAgree
{
   
    self = [super init];
    if (self) {
        _title = title;
       _msg = msg;
        _showAgreeProtocol = showAgree;
        self.backgroundColor = [UIColor clearColor];
        [self setUpUI];
    }
    return self;
    
}


- (instancetype)initWithTitle:(NSString *)title
                          msg:(NSString *)msg
{
   
    self = [super init];
    if (self) {
        _title = title;
       _msg = msg;
      _showAgreeProtocol = NO;

        self.backgroundColor = [UIColor clearColor];
        [self setUpUI];
    }
    return self;
    
}



- (void)setUpUI
{
    self.frame = [UIScreen mainScreen].bounds;
    [self addSubview:self.container];
    [self.container addSubview:self.titleLb];
    [self.container addSubview:self.contentTxt];
    [self.container addSubview:self.enterBtn];
    
    // 判断是否为"未入账收益说明"弹窗，应用特殊样式
    BOOL isIncomeDescription = [_title isEqualToString:@"未入账收益说明"];
    
    CGFloat containerX = isIncomeDescription ? 60 : 35;  // 弹窗更窄
    
    CGFloat containerW = Screen_W-2*containerX;
    
    
    [self.container mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.mas_centerX);
        make.centerY.equalTo(self.mas_centerY);
        make.width.equalTo(@(containerW));
        make.height.equalTo(@(300));
    }];
    
    CGFloat titleH = 50;
    
    [self.titleLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.container.mas_top);
        make.left.equalTo(self.container.mas_left);
        make.right.equalTo(self.container.mas_right);
        make.height.equalTo(@(titleH));
    }];
    self.titleLb.text = _title;
    
    
    CGFloat txtX  = isIncomeDescription ? 24 : 10;  // 文字左右间距更宽
    CGFloat contentTxtW = containerW -2*txtX;
    
    CGFloat contentTxtY = isIncomeDescription ? 10 : 0;  // 稍微增加顶部间距，让弹窗更高
    
    self.contentTxt.frame = CGRectMake(txtX, 40+contentTxtY, contentTxtW, 60);
    self.contentTxt.attributedText = [self contentAs];
    [self.contentTxt sizeToFit];
    
    CGFloat contentViewHeight = self.contentTxt.frame.size.height;
    if (contentViewHeight > UIScreen.mainScreen.bounds.size.height*0.5) {
        contentViewHeight = UIScreen.mainScreen.bounds.size.height*0.5;
    }
    
    if(contentViewHeight < 50){
        contentViewHeight = 50;
    }
    
    // 如果是未入账收益说明，稍微增加内容高度
    if (isIncomeDescription && contentViewHeight < 200) {
        contentViewHeight += 20;
    }
    
    [self.contentTxt mas_makeConstraints:^(MASConstraintMaker *make) {
        //make.top.equalTo()
        make.top.equalTo(self.titleLb.mas_bottom).offset(contentTxtY);
        make.centerX.equalTo(self.container.mas_centerX);
        make.width.equalTo(@(contentTxtW));
        make.height.equalTo(@(contentViewHeight));
    }];
    
    
    CGFloat agreeViewH = 0;
    
    UIView *lastView = self.contentTxt;
    
    if(_showAgreeProtocol){
        
        agreeViewH = 30;
        
        [self.container addSubview:self.protocolLab];
        [self.container addSubview:self.protocolBtn];
        
        
        [self.protocolLab mas_makeConstraints:^(MASConstraintMaker *make) {
            //make.centerY.equalTo(self.protocolBtn.mas_centerY);
            make.top.equalTo(self.contentTxt.mas_bottom).offset(0);
            make.centerX.equalTo(self.container.mas_centerX).offset(12);
            make.height.equalTo(@(agreeViewH));
            //make.left.equalTo(self.protocolBtn.mas_right).offset(10);
        }];
        
        [self.protocolBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.equalTo(self.protocolLab.mas_centerY);
            make.right.equalTo(self.protocolLab.mas_left).offset(-5);
            make.height.width.equalTo(@(22));
        }];
        
        lastView = self.protocolLab;
    }
    
    
    CGFloat btnOffsetY = isIncomeDescription ? 24 : 20;  // 稍微增加按钮间距
    CGFloat btnH = 44;
    
    [self.enterBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(lastView.mas_bottom).offset(btnOffsetY);
        make.centerX.equalTo(self.container.mas_centerX);
        make.width.equalTo(@(170));
        make.height.equalTo(@(btnH));
    }];
    
    CGFloat bottomY = isIncomeDescription ? 24 : 20;  // 稍微增加底部间距
    
    CGFloat containerH = titleH + contentTxtY + contentViewHeight + btnOffsetY +agreeViewH+ btnH +bottomY;
    
    [self.container mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.mas_centerX);
        make.centerY.equalTo(self.mas_centerY);
        make.width.equalTo(@(containerW));
        make.height.equalTo(@(containerH));
    }];
    
}


- (NSAttributedString *)contentAs{
    
    NSMutableParagraphStyle* paraStyle = [[NSMutableParagraphStyle alloc]init];
   // paraStyle.alignment = NSTextAlignmentCenter;
    //paraStyle.lineBreakMode = NSLineBreakByCharWrapping;
    //paraStyle.lineSpacing = 5;
    
    // 判断是否为"未入账收益说明"弹窗，应用特殊样式
    BOOL isIncomeDescription = [_title isEqualToString:@"未入账收益说明"];
    UIFont *font = isIncomeDescription ? GCFont_Regular(12) : GCFont_Regular(14);  // 字体更小
    UIColor *textColor = isIncomeDescription ? [UIColor colorWithHexString:@"#CCCCCC"] : GCColor_Text1;  // 颜色改为CCCCCC
    
    NSAttributedString* attributeStr = [[NSAttributedString alloc]initWithString:self.msg attributes:@{NSFontAttributeName : font, NSForegroundColorAttributeName:textColor,NSParagraphStyleAttributeName : paraStyle, NSKernAttributeName:@(1)}];
    
    return attributeStr;
}



#pragma mark - getter
- (UIView *)container
{
    if(!_container){
        _container = UIView.new;
        _container.layer.cornerRadius = 21;
        _container.backgroundColor = UIColor.whiteColor;
        _container.tag = 9999;
    }
    return _container;
}

- (UILabel *)titleLb
{
    if(!_titleLb){
        _titleLb = UILabel.new;
        _titleLb.textColor = GCColor_Text1;
        _titleLb.font = GCFont_Semibold(22);
        _titleLb.textAlignment = NSTextAlignmentCenter;
       
    }
    return _titleLb;
}

- (UITextView *)contentTxt
{
    if(!_contentTxt){
        _contentTxt = [[UITextView alloc]initWithFrame:CGRectZero];
        _contentTxt.scrollEnabled = YES;
        _contentTxt.editable = NO;
        _contentTxt.selectable = NO;
    }
    return _contentTxt;
}

- (UIButton *)enterBtn
{
    if(!_enterBtn){
        _enterBtn = UIButton.new;
        _enterBtn.backgroundColor = GCColor_Main;
        [_enterBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        [_enterBtn setTitle:@"我知道了" forState:UIControlStateNormal];
        _enterBtn.titleLabel.font = GCFont_Regular(16);
        [_enterBtn addTarget:self action:@selector(enterActions:) forControlEvents:UIControlEventTouchUpInside];
        _enterBtn.layer.cornerRadius = 5;
    }
    return _enterBtn;
}


- (UIButton *)protocolBtn {
    if (!_protocolBtn) {
        _protocolBtn = [UIButton new];
        UIImage *iconNormalImage = [GCModuleService imageNamed:@"icon_unselect_gray_22"];
        UIImage *iconSelectedImage = [GCModuleService imageNamed:@"icon_select_red_22"];
        [_protocolBtn mwui_setEnlargeEdgeWithLen:10];
        [_protocolBtn addTarget:self action:@selector(protocolClicked:) forControlEvents:UIControlEventTouchUpInside];
        [_protocolBtn setImage:iconNormalImage forState:UIControlStateNormal];
        [_protocolBtn setImage:iconSelectedImage forState:UIControlStateSelected];
        
    }
    return _protocolBtn;
}


-(UILabel *)protocolLab{
    if (!_protocolLab) {
        _protocolLab = [UILabel new];
        _protocolLab.textColor = GCColor_Text1;
        _protocolLab.font = GCFont_Regular(14);
        _protocolLab.text = @"我已阅读并同意上述积分收费标准";
    }
    return _protocolLab;
}


- (void)setProtocolText:(NSString *)text
{
    self.protocolLab.text = text;
}



#pragma mark - actions

- (void)enterActions:(UIButton *)btn
{
    
    if(_showAgreeProtocol && !self.protocolBtn.selected){
        MWToast.showMsg(@"请阅读并同意协议");
        return;
    }
    
    !_agreeHandler ?: _agreeHandler();
    
    if(self.superview) [self removeFromSuperview];

}

- (void)protocolClicked:(UIButton *)button
{
    button.selected = !button.selected;
}

#pragma mark - public

+ (QX9_GCCommonProtocolView_MY7*)unlockWeChatView
{
    NSString *h1 = @"1、微信特权指可以通过平台向对方发起微信分享的申请，在对方同意的情况下，由对方填写个人微信并进行发送;\n";
    NSString *h2 = @"2、平台只提供双方可以进行微信分享的功能，不提供微信认证服务，微信真实性由微信分享本人负责;\n";
    NSString *h3 = @"3、通过以上方式，双方在微信上的交流，平台概不参与，本平台为付费聊天平台，用户之间的交友属于双向选择的过程，平台尊其重自由平等的交友，不承诺任何一方必然出现某些交友行为，比如回复消息、见面、交往、结婚等;\n";
    NSString *h4 = @"4、请勿在微信上进行红包，转账等交易，谨防诈骗，脱离平台后用户之间的任何行为，包括交易等，平台概不负责;\n";
    NSString *h5 = @"5、平台不支持以“约”的名义线下见面，首页有防诈骗指南，请认真阅读，请在您理解并同意相关玩法和风险后再进行体验!\n";
    NSString *h6 = @"6、微信特权解锁属于平台活动，平台享有最终解释权!";
    
    NSString *msg = [NSString stringWithFormat:@"%@%@%@%@%@%@",h1,h2,h3,h4,h5,h6];
    
    QX9_GCCommonProtocolView_MY7 *view =  [[QX9_GCCommonProtocolView_MY7 alloc] initWithTitle:@"微信解锁提醒" msg:msg];
   
  
    return view;
}

+ (void)showVideoProtocolView
{
    NSString *h1 = @"      为提高内容曝光最及发布效率您同意您在本平台的账号所发布的全部内容均授权本平台以您的账号自动同步、发布至本平台公司及其关联方、授权方运营的全部产品包括但不限于在当前或其他网站、应用程序、产品或终端设备等。您在本平台发布市、修改、删除内容的操作均会同步到上述产品。任何经由本平台提供的服务,以上传、张贴、发送电子邮件或其他方式传送的文字、图片、音乐、视频、音频、声音、对话等各种形式的内容,无论系公开还是私下传送均由内容提供者、上传者承担责任。\n\n";
    NSString *h2 = @"      为了您使用软件及相关服务，上传、发布或传输的内容(具体包括但不限于文字、图片、音乐、视频、音频、声音、对话等各种形式的内容)得到更好的分享及推广扩大您的影响力您确认本平台可以为前述您的内容提供额外的一些展示和推广机会，您确认前述您的内容将由本平台及其关联公司、承继公司以及前述主体所认可的第三方在全球范围内免费地、非独家地、可许可第三方地使用(包括但不限于通过行使其复制权、改编权、翻译权，汇编权、表演权、信息网络传播权等途径进行公开传播、制作衍生品等使用方式)，且您确认前述您的内容使用的范围包括了您在前述内容中展示的肖像、音频内容、姓名、商标、品牌、名称、标识等内容。您同意本平台和本平台认可的第三方为宣传推广自身之目的的自行或许可第三方使用前述您的前述内容。若您不希望本平台(包括平台认可的第三方)继续使用全部或部分前述您的内容，您可可以联系客服撤销您的前述确认";

    NSString *msg = [NSString stringWithFormat:@"%@%@",h1,h2];
    
    QX9_GCCommonProtocolView_MY7 *alertV =  [[QX9_GCCommonProtocolView_MY7 alloc] initWithTitle:@"协议说明" msg:msg];
    
    UIView *containerView = (UIView *)[alertV viewWithTag:9999];
    containerView.layer.cornerRadius = 10;
    
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:alertV alertOption:(MWAlerterOptionCenter) hideWhenTouchOutside:YES];
    //    maker.style.backgroundColor = UIColor.clearColor;
   
     [MWAlerter alertMaker:maker];
}


+ (void)showMalePayProtocolView
{
    // 女用户不显示
    if(MWCache.user.isFemale) return;
    // 邀请男用户才提示
    if(!MWCache.user.setInviteCode) return;
    if(MWCache.agreePayProtocol) return;
    
    NSString *h1 = @"1、本平台为合法注册并独立运营的付费语聊平台，请充分了解产品玩法后再进行消费；\n\n";
    NSString *h2 = @"2、本平台未与任何个人或机构合作开展其他业务，如投资理财、产品及服务消费等，您属于通过其他人邀请进入本平台，请认真辨别真假，不要轻信陌生人，私下进行转账，发红包，付费其他网站/App存在诈骗风险，谨防诈骗！\n\n";
    
    NSString *h3 = @"3、本平台从未向客户提供超出本平台服务内容的承诺，请遵守平台聊天规则。平台严禁任何国家管控违法犯罪的行为，包括洗钱、赌博，色情交易、诈骗等，请规范自身行为，不要尝试触犯法律，否则需要本人承担相应责任和财产损失，本平台所有规则同时适用于您！";

    NSString *msg = [NSString stringWithFormat:@"%@%@%@",h1,h2,h3];
    
    //QX9_GCCommonProtocolView_MY7 *alertV =  [[QX9_GCCommonProtocolView_MY7 alloc] initWithTitle:@"受邀人安全需知协议" msg:msg];
    QX9_GCCommonProtocolView_MY7 *alertV =  [[QX9_GCCommonProtocolView_MY7 alloc] initWithTitle:@"受邀人安全需知协议" msg:msg showAgree:YES];
    [alertV setProtocolText:@"我已确认知晓并遵守安全须知协议"];
    [alertV setAgreeHandler:^{
        MWCache.agreePayProtocol = YES;
    }];
    
    UIView *containerView = (UIView *)[alertV viewWithTag:9999];
    containerView.layer.cornerRadius = 10;
    
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:alertV alertOption:(MWAlerterOptionCenter) hideWhenTouchOutside:NO];
    //    maker.style.backgroundColor = UIColor.clearColor;
   
     [MWAlerter alertMaker:maker];
}



+ (void)showGiftProtocolView
{
    NSString *h1 = @"a、通过充值/金币消费可向对方打赏礼 物，对外可获得相应积分 \n\n b、通过平台活动或者完成签到任务等方 式获得破冰礼物，可赠送他人，但不增 长双方亲密度；对方周累计获得一定数 量的升温礼物，可享受平台福利";
    
    
    //NSString *msg = [NSString stringWithFormat:@"%@%@",h1,h2];
    
    QX9_GCCommonProtocolView_MY7 *alertV =  [[QX9_GCCommonProtocolView_MY7 alloc] initWithTitle:@"礼物说明" msg:h1];
    
    UIView *containerView = (UIView *)[alertV viewWithTag:9999];
    containerView.layer.cornerRadius = 10;
    
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:alertV alertOption:(MWAlerterOptionCenter) hideWhenTouchOutside:YES];
    //    maker.style.backgroundColor = UIColor.clearColor;
   
     [MWAlerter alertMaker:maker];
}


+ (void)showBagsProtocolWithTitle:(NSString *)title des:(NSString *)des
{
    //NSString *msg = [NSString stringWithFormat:@"%@%@",h1,h2];
    
    QX9_GCCommonProtocolView_MY7 *alertV =  [[QX9_GCCommonProtocolView_MY7 alloc] initWithTitle:title msg:des];
    
    UIView *containerView = (UIView *)[alertV viewWithTag:9999];
    containerView.layer.cornerRadius = 10;
    
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:alertV alertOption:(MWAlerterOptionCenter) hideWhenTouchOutside:YES];
    //    maker.style.backgroundColor = UIColor.clearColor;
   
     [MWAlerter alertMaker:maker];
}

@end
