//
//  GCAccostTableViewCell.m
//  AFBrowser
//
//  Created by pst on 2022/5/11.
//

#import "TCYGCAccostTableViewCell.h"
#import <GCPublic/GCPublic.h>
#import "TCYGCAccostListModel.h"
#import "TCYGCAccostPlayVoiceView.h"

@interface TCYGCAccostTableViewCell()
/* 文字背景气泡 */
@property(nonatomic,strong)UIImageView *bgImg;
/* 文字描述 */
@property(nonatomic,strong)UILabel *wordLab;
/* 审核中 */
@property(nonatomic,strong)UILabel *checkLab;
/* 箭头 */
@property(nonatomic,strong)UIImageView *arrowImg;
/* 分割线 */
@property(nonatomic,strong)UIView *lineView;
/* 语音view */
@property(nonatomic,strong)GCAccostPlayVoiceView *voiceView;

/* 图片view */
@property (nonatomic,strong)UIImageView *iconImgView;
@end

@implementation TCYGCAccostTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        [self configSubview];
    }
    return self;
}

#pragma mark - data

-(void)setModel:(GCAccostItemModel *)model{
    _model = model;
    [self updateMasUIWithModel:model];
    // 文本
    if (model.type == GCAccostTypeWord) {
        // 文本内容
        self.wordLab.text = model.content.length ? model.content : @"添加文字搭讪语";
        self.wordLab.textColor = model.content.length ? GCColor_Text1 : GCColor_Text4;
        // 审核状态
        self.checkLab.hidden = model.status == GCAccostStatuTypeIng ? NO : YES;
        // 箭头
        self.arrowImg.hidden = model.status == GCAccostStatuTypeIng ? YES : NO;
    }
    // 语音
    else if (model.type == GCAccostTypeVoice){
        // 文本内容
        self.wordLab.text = model.content.length ? @"" : @"添加语音搭讪语";
        self.wordLab.textColor = GCColor_Text4;
        // 审核状态
        self.checkLab.hidden = model.status == GCAccostStatuTypeIng ? NO : YES;
        // 箭头
        self.arrowImg.hidden = model.status == GCAccostStatuTypeIng ? YES : NO;
        // 语音内容：
        NSString *times = [NSString stringWithFormat:@"%.0f''",ceil(model.duration/1000.0)];
        if (model.content.length) {
            [self.voiceView updateVoiceUrl:model.content voiceLen:[times intValue]];
        }
        
    }
    //图片
    else if(model.type == GCAccostTypePicture){
        self.wordLab.text = model.content.length ? @"" : @"添加图片搭讪语";
        self.wordLab.textColor = GCColor_Text4;
        // 审核状态
        self.checkLab.hidden = model.status == GCAccostStatuTypeIng ? NO : YES;
        // 箭头
        self.arrowImg.hidden = model.status == GCAccostStatuTypeIng ? YES : NO;
        
        if(model.content){
            [self.iconImgView sd_setImageWithURL:[NSURL URLWithString:model.content] placeholderImage:PlaceholderImage_Default];
            
        }
    }
}

// 更新约束
-(void)updateMasUIWithModel:(GCAccostItemModel *)model{
    // 文本
    if (model.type == GCAccostTypeWord) {
        self.voiceView.hidden = YES;
        self.iconImgView.hidden = YES;
        // tip
        [self.bgImg mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(16);
            make.top.mas_equalTo(20);
            make.bottom.mas_equalTo(-20);
            make.height.mas_greaterThanOrEqualTo(40);
        }];
        // 语音view
        [self.voiceView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.height.mas_equalTo(0);
        }];
        [self.iconImgView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.height.width.mas_equalTo(0);
        }];
    }
    // 语音
    else if (model.type == GCAccostTypeVoice){
        if (model.content.length > 0 && model.duration > 0) {
            self.voiceView.hidden = NO;
            // tip
            [self.bgImg mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.height.mas_equalTo(0);
            }];
            // 语音view
            [self.voiceView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.left.mas_equalTo(16);
                make.top.mas_equalTo(20);
                make.bottom.mas_equalTo(-20);
                make.height.mas_equalTo(36);
               // make.height.mas_equalTo(60);
            }];
        }
        else{
            self.voiceView.hidden = YES;
            // tip
            [self.bgImg mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.left.mas_equalTo(16);
                make.top.mas_equalTo(20);
                make.bottom.mas_equalTo(-20);
                make.height.mas_greaterThanOrEqualTo(40);
            }];
            // 语音view
            [self.voiceView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.height.mas_equalTo(0);
            }];
        }
        
        self.iconImgView.hidden = YES;
        [self.iconImgView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.height.width.mas_equalTo(0);
        }];
    }
    // 图片
    else if(model.type == GCAccostTypePicture){
        self.voiceView.hidden = YES;
        // 有图片
        if(model.content.length >0){
            self.iconImgView.hidden = NO;
            [self.bgImg mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.height.mas_equalTo(0);
            }];
            
            [self.iconImgView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.left.mas_equalTo(16);
                make.top.mas_equalTo(20);
                make.height.mas_equalTo(60);
                make.width.mas_equalTo(60);
                make.bottom.mas_equalTo(-20);
            }];
        }else{
            self.iconImgView.hidden = YES;
            //tips
            [self.bgImg mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.left.mas_equalTo(16);
                make.top.mas_equalTo(20);
                make.bottom.mas_equalTo(-20);
                make.height.mas_greaterThanOrEqualTo(40);
            }];
            
            [self.iconImgView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.height.width.mas_equalTo(0);
            }];
        }
        
        [self.voiceView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.height.mas_equalTo(0);
        }];
    }
    
}

#pragma mark - UI

-(void)configSubview{
    // 背景气泡
    [self.contentView addSubview:self.bgImg];
    [self.bgImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(16);
        make.top.mas_equalTo(20);
        make.bottom.mas_equalTo(-20);
        make.height.mas_greaterThanOrEqualTo(40);
    }];
    // 文字描述
    [self.bgImg addSubview:self.wordLab];
    [self.wordLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(14);
        make.right.mas_equalTo(-14);
        make.top.mas_equalTo(10);
        make.bottom.mas_equalTo(-10);
        make.width.mas_lessThanOrEqualTo(170);
    }];
    // 审核中
    [self.contentView addSubview:self.checkLab];
    [self.checkLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-40);
        make.centerY.offset(0);
        make.height.mas_equalTo(20);
    }];
    // 箭头
    [self.contentView addSubview:self.arrowImg];
    [self.arrowImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.size.mas_equalTo(CGSizeMake(22, 22));
        make.right.mas_equalTo(-16);
        make.centerY.offset(0);
    }];
    // 分割线
    [self.contentView addSubview:self.lineView];
    [self.lineView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.bottom.equalTo(self.contentView);
        make.height.mas_equalTo(0.5);
    }];
    // 语音搭讪语view
    [self.contentView addSubview:self.voiceView];
    [self.voiceView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(16);
        make.top.mas_equalTo(20);
        make.bottom.mas_equalTo(-20);
        make.height.mas_equalTo(36);
    }];
    
    // 图片搭讪语句
    [self.contentView addSubview:self.iconImgView];
    [self.iconImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(16);
        make.top.mas_equalTo(20);
       // make.width.mas_equalTo(60);
        make.height.mas_equalTo(60);
        make.width.mas_equalTo(60);
        make.bottom.mas_equalTo(-20);
    }];
    
}

-(UIImageView *)bgImg{
    if (!_bgImg) {
        _bgImg = [UIImageView new];
//        _bgImg.contentMode = UIViewContentModeScaleAspectFill;
        _bgImg.image = [GCMineModuleService imageNamed:@"accost_bg_tip"];
        _bgImg.userInteractionEnabled = YES;
        UITapGestureRecognizer *singleTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(addBgAction)];
        [_bgImg addGestureRecognizer:singleTap];
    }
    return _bgImg;
}
-(UILabel *)wordLab{
    if (!_wordLab) {
        _wordLab = [UILabel new];
        _wordLab.textColor = GCColor_Text4;// GCColor_Text1
        _wordLab.font = GCFont_Regular(14);
        _wordLab.numberOfLines = 0;
    }
    return _wordLab;
}
-(UILabel *)checkLab{
    if (!_checkLab) {
        _checkLab = [UILabel new];
        _checkLab.textColor = GCColor_Red;
        _checkLab.font = GCFont_Regular(14);
        _checkLab.text = @"审核中";
    }
    return _checkLab;
}

-(UIImageView *)arrowImg{
    if (!_arrowImg) {
        _arrowImg = [UIImageView new];
        _arrowImg.contentMode = UIViewContentModeScaleAspectFill;
        _arrowImg.image = [GCModuleService imageNamed:@"icon_arrow_right_black"];
    }
    return _arrowImg;
}

-(UIView *)lineView{
    if (!_lineView) {
        _lineView = [UIView new];
        _lineView.backgroundColor = GCColorFromStringA(@"0C101B", 0.05);
        
    }
    return _lineView;
}

-(GCAccostPlayVoiceView *)voiceView{
    if (!_voiceView) {
        _voiceView = [[GCAccostPlayVoiceView alloc] initWithFrame:CGRectZero viewType:GCAccostPlayVoiceViewTypeList];
        _voiceView.userInteractionEnabled = YES;
    }
    return _voiceView;
}



-(UIImageView *)iconImgView{
    if (!_iconImgView) {
        _iconImgView = [UIImageView new];
       // CGFloat headerImgHeight = 70;
        GCViewRadius(_iconImgView, 6);
        _iconImgView.contentMode = UIViewContentModeScaleAspectFill;
        
       // _iconImgView.backgroundColor = [UIColor redColor];
        
    }
    return _iconImgView;
}

#pragma mark - event
// 点击气泡
-(void)addBgAction{
    if ([self.delegate respondsToSelector:@selector(didTipBgViewActionWithModel:)]) {
        [self.delegate didTipBgViewActionWithModel:self.model];
    }
}
@end
