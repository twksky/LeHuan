//
//  LHMSGAllCell.m
//  LeHuanApp
//
//  Created by twksky on 2024/12/21.
//

#import "LHMSGAllCell.h"
#import "YYLabel.h"


@implementation LHMSGAllCell

@end

@implementation MiBaseNoneCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
    self.selectionStyle = UITableViewCellSelectionStyleNone;
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end

@implementation MiMessageNoneBaseTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier
{
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        [self forGoUI];
        self.backgroundColor = [UIColor clearColor];
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        
        UILongPressGestureRecognizer *longRecognizer = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(longPressRecognizer:)];
        longRecognizer.minimumPressDuration = 0.5;
        [self.qiPaoView addGestureRecognizer:longRecognizer];
        
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(press:)];
        [self addGestureRecognizer:tap];
    }
    return self;
}

#pragma mark - UI

- (void)forGoUI {
    [self.contentView addSubview:self.qiPaoView];
    [self.contentView addSubview:self.headImageView];
    [self.contentView addSubview:self.lhActivDicView];
    [self.contentView addSubview:self.lhReSendBtn];
}

#pragma mark - Getter and Setter

- (MiMessagelh_cellH_eadView *)headImageView {
    if (_headImageView == nil) {
        _headImageView = [[MiMessagelh_cellH_eadView alloc] init];
//        [_headImageView setColor:Color(@"219, 220, 220") bording:0.0];
        UITapGestureRecognizer *tapGes = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(headClicked)];
        [_headImageView addGestureRecognizer:tapGes];
        _headImageView.onClick(^(){
            if (self.modelFrame.model.isME) {
                return;
            }
        });
    }
    return _headImageView;
}

- (UIImageView *)qiPaoView {
    if (_qiPaoView == nil) {
        _qiPaoView = [[UIImageView alloc] init];
        _qiPaoView.userInteractionEnabled = YES;
    }
    return _qiPaoView;
}

- (UIActivityIndicatorView *)lhActivDicView {
    if (_lhActivDicView == nil) {
        _lhActivDicView = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleGray];
    }
    return _lhActivDicView;
}

-(UILabel *)lhTimeLabel{
    if (_lhTimeLabel == nil) {
        _lhTimeLabel = [[UILabel alloc]init];
        _lhTimeLabel.h = 20;
        _lhTimeLabel.y = 10;
        _lhTimeLabel.font = Fnt(12);
        _lhTimeLabel.textAlignment = NSTextAlignmentCenter;
//        _lhTimeLabel.backgroundColor = Color(@"#000000,0.3");
        _lhTimeLabel.backgroundColor = [UIColor clearColor];
        _lhTimeLabel.textColor = Color(@"#999999");
        [self addSubview:_lhTimeLabel];
    }
    return _lhTimeLabel;
}

- (UIButton *)lhReSendBtn {
    if (_lhReSendBtn == nil) {
        _lhReSendBtn = [[UIButton alloc] init];
        _lhReSendBtn.frame = CGRectMake(0, 0, 40, 22);
        _lhReSendBtn.corner = 11;
        _lhReSendBtn.str(@"resend").fnt(11).color(@"#FFFFFF").bgColor(@"#FF506D");
        [_lhReSendBtn addTarget:self action:@selector(lhReSendBtnClick:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _lhReSendBtn;
}

#pragma mark - Respond Method

- (void)lhReSendBtnClick:(UIButton *)btn {
    if ([self.longPressDelegate respondsToSelector:@selector(lhReSendBtnFunc:)]) {
        [self.longPressDelegate lhReSendBtnFunc:self];
    }
}

- (void)setModelFrame:(LHMessageFrameModel *)modelFrame
{
    _modelFrame = modelFrame;
    
    LHMessageModel *messageModel = modelFrame.model;
    self.headImageView.frame = modelFrame.lh_HeadFrame;
    self.qiPaoView.frame = modelFrame.lhQiPViewFrame;
    if (modelFrame.lh_HeadFrame.origin.y != modelFrame.lhQiPViewFrame.origin.y) {
        NSLog(@"~~~~~~~~~~~~`");
    }
    BOOL isSender = messageModel.isME;
    
    if (isSender) {    // 发送者
        self.lhActivDicView.frame  = modelFrame.lh_activity_Frame;
        self.lhReSendBtn.frame   = modelFrame.lh_retry_Frame;
        self.qiPaoView.img(@"img_xiaoxi_ziji").highImg(@"img_xiaoxi_ziji");
        
        switch (modelFrame.model.deliveryState) { // 发送状态
            case Go_Socket_Send_State_Sending_Delivering:
            {
                [self.lhActivDicView setHidden:NO];
                [self.lhReSendBtn setHidden:YES];
                [self.lhActivDicView startAnimating];
            }
                break;
            case Go_Socket_Send_State_AlreadyDelivered:
            {
                [self.lhActivDicView stopAnimating];
                [self.lhActivDicView setHidden:YES];
                [self.lhReSendBtn setHidden:YES];
                
            }
                break;
            case Go_Socket_Send_State_EorroFailure:
            {
                [self.lhActivDicView stopAnimating];
                [self.lhActivDicView setHidden:YES];
                [self.lhReSendBtn setHidden:NO];
            }
                break;
            default:
                break;
        }
        
        [self.headImageView.imageView sd_setImageWithURL:Url(modelFrame.model.sendUser.head)];
        
    } else {    // 接收者
        self.lhReSendBtn.hidden  = YES;
            self.qiPaoView.img(@"img_xiaoxi_bieren").highImg(@"img_xiaoxi_bieren");
        if (modelFrame.model.socketEnum == Go_Socket_Type_Notice) {
            self.headImageView.imageView.img(@"#lh_logo_sys");
        }else{
            [self.headImageView.imageView sd_setImageWithURL:Url(modelFrame.model.sendUser.head)];
        }
    }
    
    if (modelFrame.timeH) {
        self.lhTimeLabel.hidden = NO;
        self.lhTimeLabel.text = [LHAppUtiTool miMsgTimeFunc:modelFrame.model.sendTime];
        [self.lhTimeLabel sizeToFit];
        self.lhTimeLabel.w = self.lhTimeLabel.w + 20;
        self.lhTimeLabel.h = 20;
        self.lhTimeLabel.corner = 4;
        self.lhTimeLabel.cx = fScreenWidth/2;
    }else{
        self.lhTimeLabel.hidden = YES;
    }
    
    if (self.report) {
        
    }
    
}

-(void)setReport:(BOOL)report{
    _report = report;
    if (_report == YES) {
        for (UIGestureRecognizer *ggg in self.gestureRecognizers) {
            [self removeGestureRecognizer:ggg];
        }
    }
}

-(UIImageView *)selectIcon{
    if (!_selectIcon) {
        _selectIcon = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"news_ic_weixuan"]];
        [self addSubview:_selectIcon];
    }
    return _selectIcon;
}

- (void)headClicked
{
    if ([self.longPressDelegate respondsToSelector:@selector(lhHeadClickFunc:)]) {
        [self.longPressDelegate lhHeadClickFunc:_modelFrame];
    }
}

#pragma mark - longPress delegate

- (void)longPressRecognizer:(UILongPressGestureRecognizer *)recognizer
{
    if ([recognizer locationInView:self.qiPaoView].x>=0) {
        if ([recognizer locationInView:self.qiPaoView].x<=self.qiPaoView.w) {
            if ([recognizer locationInView:self.qiPaoView].y>=0) {
                if ([recognizer locationInView:self.qiPaoView].y<=self.qiPaoView.h) {
                    if ([self.longPressDelegate respondsToSelector:@selector(longPress:)]) {
                        [self.longPressDelegate longPress:recognizer];
                        return;
                    }
                }
            }
        }
    }
    if ([self.longPressDelegate respondsToSelector:@selector(pressOut:)]) {
        [self.longPressDelegate pressOut:recognizer];
    }
}

- (void)press:(UILongPressGestureRecognizer *)recognizer
{
    if ([recognizer locationInView:self.qiPaoView].x>=0) {
        if ([recognizer locationInView:self.qiPaoView].x<=self.qiPaoView.w) {
            if ([recognizer locationInView:self.qiPaoView].y>=0) {
                if ([recognizer locationInView:self.qiPaoView].y<=self.qiPaoView.h) {
                    if ([self.longPressDelegate respondsToSelector:@selector(press:)]) {
                        [self.longPressDelegate press:recognizer];
                        return;
                    }
                }
            }
        }
    }
    if ([self.longPressDelegate respondsToSelector:@selector(pressOut:)]) {
        [self.longPressDelegate pressOut:recognizer];
    }
}

@end

@implementation MiMessagelh_cellH_eadView

- (instancetype)init
{
    if (self = [super init]) {
        [self imageView];
        self.layer.masksToBounds  = YES;
        self.backgroundColor      = [UIColor clearColor];
        self.contentMode = UIViewContentModeScaleAspectFill;
    }
    return self;
}

- (void)setFrame:(CGRect)frame
{
    [super setFrame:frame];
}

- (void)layoutSubviews
{
    self.layer.cornerRadius = 4;
    self.imageView.w = self.frame.size.width - _borderGap;
    self.imageView.h = self.frame.size.height - _borderGap;
    self.imageView.cx = self.w*0.5;
    self.imageView.cy = self.h*0.5;
}

- (UIImageView *)imageView
{
    if (nil == _imageView) {
        UIImageView *imageV = [[UIImageView alloc] init];
        imageV.layer.masksToBounds = YES;
        [self addSubview:imageV];
        _imageView = imageV;
        _imageView.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _imageView;
}

@end

@implementation MiMessagePicTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier
{
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        [self.contentView addSubview:self.pic];
    }
    return self;
}

// Method
- (void)setModelFrame:(LHMessageFrameModel *)modelFrame
{
    [super setModelFrame:modelFrame];
    
    // 设置label的解析器
    //    NSMutableAttributedString *text = [[NSMutableAttributedString alloc] initWithString:modelFrame.model.content];
    //    text.yy_font = Fnt(16);
    //    self.lhChattxtLabel.textParser = [LHAppUtiTool emojiParserFunc];
    //    [self.lhChattxtLabel.textParser parseText:text selectedRange:NULL];
    
    // 创建文本容器
    YYTextContainer *container = [YYTextContainer new];
    CGFloat widthConstraintMax = fScreenWidth - 34 - 100;
    if (self.report) {
        widthConstraintMax = fScreenWidth - 34 - 100 - 30;
    }
    container.size = CGSizeMake(widthConstraintMax, CGFLOAT_MAX);
    container.maximumNumberOfRows = 0;
    
    // 设置布局
    if (modelFrame.model.body.miIMGSandboxPath) {
        
        NSString * path =NSHomeDirectory();
        
        NSString * Pathimg =[path stringByAppendingString:Str(@"/Documents/%@.png",modelFrame.model.body.miIMGSandboxPath)];
        
        @autoreleasepool {
            //        [self.pic setImage:[[UIImage alloc]initWithContentsOfFile:Pathimg]];
            [self.pic setImage:[UIImage imageNamed:Pathimg]];
            [self miFitPicFunc:self.pic.image fitPicModelF:modelFrame];
        }
        
    }else if (modelFrame.model.body.image){
        
        [self.pic sd_setImageWithURL:Url(modelFrame.model.body.image) completed:^(UIImage * _Nullable image, NSError * _Nullable error, SDImageCacheType cacheType, NSURL * _Nullable imageURL) {
                    [self miFitPicFunc:image fitPicModelF:modelFrame];
        }];
        
    }else{
        [self.pic setImage:nil];
    }
    
    self.pic.frame = modelFrame.lhQiPViewFrame;
    self.headImageView.frame = modelFrame.lh_HeadFrame;
    
    self.qiPaoView.hidden = YES;
}

- (void)miGoOpenURL:(NSURL *)url
{
    
}

- (void)miSpFunc:(NSURL *)url
{
    [self routerEventWithName:@"MiRoutEventURLSkip"
                     userInfo:@{@"url"   : url
                                }];
}

- (void)longPressRecognizer:(UILongPressGestureRecognizer *)recognizer
{
    if ([recognizer locationInView:self.pic].x>=0) {
        if ([recognizer locationInView:self.pic].x<=self.pic.w) {
            if ([recognizer locationInView:self.pic].y>=0) {
                if ([recognizer locationInView:self.pic].y<=self.pic.h) {
                    if ([self.longPressDelegate respondsToSelector:@selector(longPress:)]) {
                        [self.longPressDelegate longPress:recognizer];
                        return;
                    }
                }
            }
        }
    }
    if ([self.longPressDelegate respondsToSelector:@selector(pressOut:)]) {
        [self.longPressDelegate pressOut:recognizer];
    }
}

- (void)press:(UILongPressGestureRecognizer *)recognizer
{
    if ([recognizer locationInView:self.pic].x>=0) {
        if ([recognizer locationInView:self.pic].x<=self.pic.w) {
            if ([recognizer locationInView:self.pic].y>=0) {
                if ([recognizer locationInView:self.pic].y<=self.pic.h) {
                    if ([self.longPressDelegate respondsToSelector:@selector(press:)]) {
                        [self.longPressDelegate press:recognizer];
                        return;
                    }
                }
            }
        }
    }
    if ([self.longPressDelegate respondsToSelector:@selector(pressOut:)]) {
        [self.longPressDelegate pressOut:recognizer];
    }
}

-(void)miFitPicFunc:(UIImage *)img fitPicModelF:(LHMessageFrameModel *)tempModel{
    CGRect picF = tempModel.lhQiPViewFrame;
    if (picF.size.width != picF.size.height) {
        self.pic.frame = picF;
        return;
    }
    if (img.size.width<=img.size.height) {
        
        ///长长长长长长长长长长长长长长长长长长长长长长长长长长长图
        
        if (img.size.width<=0) {
            self.pic.contentMode = UIViewContentModeScaleAspectFill;
            self.pic.layer.masksToBounds = NO;
            self.pic.frame = picF;
            
            return;
        }
        if (img.size.height<=0) {
            self.pic.contentMode = UIViewContentModeScaleAspectFill;
            self.pic.layer.masksToBounds = NO;
            self.pic.frame = picF;
            
            return;
        }
        
        if (tempModel.model.isME) {
            //主动
            self.pic.contentMode = UIViewContentModeScaleAspectFill;
            
            picF = CGRectMake(tempModel.lhQiPViewFrame.origin.x+tempModel.lhQiPViewFrame.size.width*(1-(img.size.width/img.size.height)), self.modelFrame.lhQiPViewFrame.origin.y, tempModel.lhQiPViewFrame.size.width/img.size.height*img.size.width,tempModel.lhQiPViewFrame.size.height);
            
            self.pic.layer.masksToBounds = YES;
        }else{
            self.pic.contentMode = UIViewContentModeScaleAspectFill;
            
            picF = CGRectMake(tempModel.lhQiPViewFrame.origin.x, self.modelFrame.lhQiPViewFrame.origin.y, tempModel.lhQiPViewFrame.size.width/img.size.height*img.size.width,tempModel.lhQiPViewFrame.size.height);
            
            self.pic.layer.masksToBounds = YES;
        }
        tempModel.lhQiPViewFrame = picF;
        self.pic.frame = picF;
        self.lhReSendBtn.x = CGRectGetMinX(self.pic.frame)-40-20;
        self.lhActivDicView.x = CGRectGetMinX(self.pic.frame)-40-20;
        
//        self.lhActivDicView.frame  = tempModel.lh_activity_Frame;
//        self.lhReSendBtn.frame   = tempModel.lh_retry_Frame;
//        self.modelFrame = tempModel;
        self.modelFrame.lh_retry_Frame = CGRectMake(CGRectGetMinX(self.pic.frame)-40-20, self.modelFrame.lh_retry_Frame.origin.y, self.modelFrame.lh_retry_Frame.size.width, self.modelFrame.lh_retry_Frame.size.height);
        [[NSNotificationCenter defaultCenter] postNotificationName:@"lh_db_ChatTV_Refresh刷新" object:nil];
        
        return;
    }else{
        
        ///宽宽宽宽宽宽宽宽宽宽宽宽宽宽宽宽宽宽宽宽宽宽宽图
        if (img.size.width<=0) {
            self.pic.contentMode = UIViewContentModeScaleAspectFill;
            self.pic.layer.masksToBounds = NO;
            self.pic.frame = picF;
            
            return;
        }
        if (img.size.height<=0) {
            self.pic.contentMode = UIViewContentModeScaleAspectFill;
            self.pic.layer.masksToBounds = NO;
            self.pic.frame = picF;
            
            return;
        }
        
        if (tempModel.model.isME) {
            //主动
            self.pic.contentMode = UIViewContentModeScaleAspectFit;
            
            self.modelFrame.model = self.modelFrame.model;
            self.pic.layer.masksToBounds = YES;
            
            CGFloat miwtowwwwww = tempModel.lhQiPViewFrame.size.width*1.00f*img.size.width/img.size.height;
            
            picF = CGRectMake(tempModel.lhQiPViewFrame.origin.x-(miwtowwwwww-self.modelFrame.lhQiPViewFrame.size.width), self.modelFrame.lhQiPViewFrame.origin.y, miwtowwwwww,tempModel.lhQiPViewFrame.size.height);
            self.modelFrame.lhQiPViewFrame = CGRectMake(self.modelFrame.lhQiPViewFrame.origin.x, self.modelFrame.lhQiPViewFrame.origin.y, self.modelFrame.lhQiPViewFrame.size.width, picF.size.height);
//            self.modelFrame.isPicccccc = YES;
            
        }else{
            self.pic.contentMode = UIViewContentModeScaleAspectFill;
            
            self.modelFrame.model = self.modelFrame.model;
            self.pic.layer.masksToBounds = YES;
            
            CGFloat miwtowwwwww = tempModel.lhQiPViewFrame.size.width*1.00f*img.size.width/img.size.height;
            
            picF = CGRectMake(tempModel.lhQiPViewFrame.origin.x-(miwtowwwwww-self.modelFrame.lhQiPViewFrame.size.width), self.modelFrame.lhQiPViewFrame.origin.y, miwtowwwwww,tempModel.lhQiPViewFrame.size.height);
            self.modelFrame.lhQiPViewFrame = CGRectMake(self.modelFrame.lhQiPViewFrame.origin.x, self.modelFrame.lhQiPViewFrame.origin.y, self.modelFrame.lhQiPViewFrame.size.width, picF.size.height);
//            self.modelFrame.isPicccccc = YES;
            
        }
        tempModel.lhQiPViewFrame = picF;
        self.pic.frame = picF;
        self.lhReSendBtn.x = CGRectGetMinX(self.pic.frame)-40-20;
        self.lhActivDicView.x = CGRectGetMinX(self.pic.frame)-40-20;
    
//        self.lhActivDicView.frame  = tempModel.lh_activity_Frame;
//        self.lhReSendBtn.frame   = tempModel.lh_retry_Frame;
//        self.modelFrame = tempModel;
        self.modelFrame.lh_retry_Frame = CGRectMake(CGRectGetMinX(self.pic.frame)-40-20, self.modelFrame.lh_retry_Frame.origin.y, self.modelFrame.lh_retry_Frame.size.width, self.modelFrame.lh_retry_Frame.size.height);
        [[NSNotificationCenter defaultCenter] postNotificationName:@"lh_db_ChatTV_Refresh刷新" object:nil];
        
        return;
    }
}

#pragma mark - Getter and Setter
- (UIImageView *)pic
{
    if (nil == _pic) {
        _pic = [UIImageView new];
        _pic.contentMode = UIViewContentModeScaleAspectFill;
        _pic.userInteractionEnabled = YES;
        _pic.corner = 12;
    }
    return _pic;
}

#pragma mark - 压缩图片
- (NSData *)compressOriginalImage:(UIImage *)image toMaxDataSizeKBytes:(CGFloat)size
{
    UIImage *OriginalImage = image;
    
    // 句代码 会有一个范围 例如500m 会是 100m～500k
    NSData * data = UIImageJPEGRepresentation(image, 1.0);
    CGFloat dataKBytes = data.length/1000.0;
    CGFloat maxQuality = 0.9f;
    
    // 执行while循环 如果第一次压缩不会小雨100k 那么减小尺寸在重新开始压缩
    while (dataKBytes > size)
    {
        while (dataKBytes > size && maxQuality > 0.1f)
        {
            maxQuality = maxQuality - 0.1f;
            data = UIImageJPEGRepresentation(image, maxQuality);
            dataKBytes = data.length / 1000.0;
            if(dataKBytes <= size )
            {
                return data;
            }
        }
        OriginalImage =[self compressOriginalImage:OriginalImage toWidth:OriginalImage.size.width * 0.8];
        image = OriginalImage;
        data = UIImageJPEGRepresentation(image, 1.0);
        dataKBytes = data.length / 1000.0;
        maxQuality = 0.9f;
    }
    return data;
}

#pragma mark - 改变图片的大小
-(UIImage *)compressOriginalImage:(UIImage *)image toWidth:(CGFloat)targetWidth
{
    CGSize imageSize = image.size;
    CGFloat Originalwidth = imageSize.width;
    CGFloat Originalheight = imageSize.height;
    CGFloat targetHeight = Originalheight / Originalwidth * targetWidth;
    UIGraphicsBeginImageContext(CGSizeMake(targetWidth, targetHeight));
    [image drawInRect:CGRectMake(0,0,targetWidth,  targetHeight)];
    UIImage* newImage = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return newImage;
}

@end

@implementation MiMessageTxtTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier
{
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        UILongPressGestureRecognizer *longRecognizer = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(longPressRecognizer:)];
        longRecognizer.minimumPressDuration = 0.5;
        [self.lhChattxtLabel addGestureRecognizer:longRecognizer];
        [self.contentView addSubview:self.lhChattxtLabel];
    }
    return self;
}

// Method
- (void)setModelFrame:(LHMessageFrameModel *)modelFrame
{
    [super setModelFrame:modelFrame];
    
    // 设置label的解析器
    NSMutableAttributedString *text = [[NSMutableAttributedString alloc] initWithString:modelFrame.model.body.text];
    text.yy_font = Fnt(16);
    self.lhChattxtLabel.textParser = [LHAppUtiTool emojiParserFunc];
    [self.lhChattxtLabel.textParser parseText:text selectedRange:NULL];
    
    // 创建文本容器
    YYTextContainer *container = [YYTextContainer new];
    CGFloat widthConstraintMax = fScreenWidth - 34 - 100;
    if (self.report) {
        widthConstraintMax = fScreenWidth - 34 - 100 - 30;
    }
    container.size = CGSizeMake(widthConstraintMax, CGFLOAT_MAX);
    container.maximumNumberOfRows = 0;
    
    // 设置布局
    YYTextLayout *layout = [YYTextLayout layoutWithContainer:container text:text];
    self.lhChattxtLabel.textLayout = layout;
    self.lhChattxtLabel.size = layout.textBoundingSize;
    self.lhChattxtLabel.frame = modelFrame.lh_chatTextLabel_Frame;
    
}

- (void)miGoOpenURL:(NSURL *)url
{
    BOOL safariCompatible = [url.scheme isEqualToString:@"http"] || [url.scheme isEqualToString:@"https"];
    if (safariCompatible && [[UIApplication sharedApplication] canOpenURL:url]) {
        [[UIApplication sharedApplication] openURL:url];
    } else {

    }
}

- (void)miSpFunc:(NSURL *)url
{
    [self routerEventWithName:@"MiRoutEventURLSkip"
                     userInfo:@{@"url"   : url
                                }];
}

- (void)longPressRecognizer:(UILongPressGestureRecognizer *)recognizer
{
    if ([recognizer locationInView:self.qiPaoView].x>=0) {
        if ([recognizer locationInView:self.qiPaoView].x<=self.qiPaoView.w) {
            if ([recognizer locationInView:self.qiPaoView].y>=0) {
                if ([recognizer locationInView:self.qiPaoView].y<=self.qiPaoView.h) {
                    if ([self.longPressDelegate respondsToSelector:@selector(longPress:)]) {
                        [self.longPressDelegate longPress:recognizer];
                        return;
                    }
                }
            }
        }
    }
    if ([self.longPressDelegate respondsToSelector:@selector(pressOut:)]) {
        [self.longPressDelegate pressOut:recognizer];
    }
    
}

- (void)press:(UILongPressGestureRecognizer *)recognizer
{
    if ([recognizer locationInView:self.qiPaoView].x>=0) {
        if ([recognizer locationInView:self.qiPaoView].x<=self.qiPaoView.w) {
            if ([recognizer locationInView:self.qiPaoView].y>=0) {
                if ([recognizer locationInView:self.qiPaoView].y<=self.qiPaoView.h) {
                    if ([self.longPressDelegate respondsToSelector:@selector(press:)]) {
                        [self.longPressDelegate press:recognizer];
                        return;
                    }
                }
            }
        }
    }
    if ([self.longPressDelegate respondsToSelector:@selector(pressOut:)]) {
        [self.longPressDelegate pressOut:recognizer];
    }
}

#pragma mark - Getter and Setter
- (YYLabel *)lhChattxtLabel
{
    if (nil == _lhChattxtLabel) {
        _lhChattxtLabel = [YYLabel new];
        _lhChattxtLabel.ignoreCommonProperties = YES;
        _lhChattxtLabel.numberOfLines = 0;
        _lhChattxtLabel.font = Fnt(16);
        _lhChattxtLabel.textColor = Color(@"#000000");
        _lhChattxtLabel.userInteractionEnabled = YES;
    }
    return _lhChattxtLabel;
}

@end

@implementation MiMessageYuYinTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier
{
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        UILongPressGestureRecognizer *longRecognizer = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(longPressRecognizer:)];
        longRecognizer.minimumPressDuration = 0.5;
        [self.lhChattxtLabel addGestureRecognizer:longRecognizer];
        [self.contentView addSubview:self.lhChattxtLabel];
        
        self.imgs = [NSMutableArray array];
        for (long a = 0; a < 36; ++a)
        {
            id name = [NSString stringWithFormat:@"xiaoxi0000%zd", a];
            UIImage *img = Img(name);
            if (nil == img) break;
            [self.imgs addObject:img];
        }
        
        self.fimgs = [NSMutableArray array];
        for (long a = 0; a < 36; ++a)
        {
            id name = [NSString stringWithFormat:@"xiaoxi0000%zd", a];
            UIImage *img = Img(name);
            if (nil == img) break;
            [self.fimgs addObject:img];
        }
        [self.contentView addSubview:self.lhRedDotView];
    }
    return self;
}

-(void)playing{
    if (!self.modelFrame.model.isME) {
        _icon.animationImages = self.fimgs;
        _icon.animationDuration = self.fimgs.count * 18.0/36.0/9;
        [_icon startAnimating];
    }else{
        _icon.animationImages = self.imgs;
        _icon.animationDuration = self.imgs.count * 18.0/36.0/9;
        [_icon startAnimating];
    }
}

-(void)stop{
    _icon.animationImages = [NSMutableArray array];
    _icon.animationDuration = 0;
    [_icon stopAnimating];
}

// Method
- (void)setModelFrame:(LHMessageFrameModel *)modelFrame
{
    [super setModelFrame:modelFrame];
    
    [_icon stopAnimating];
    
    // 设置label的解析器
    NSMutableAttributedString *text = [[NSMutableAttributedString alloc] initWithString:Str(@"         %zd \"  ",modelFrame.model.body.seconds)];
    text.yy_font = Fnt(16);
    self.lhChattxtLabel.textParser = [LHAppUtiTool emojiParserFunc];
    [self.lhChattxtLabel.textParser parseText:text selectedRange:NULL];
    
    // 创建文本容器
    YYTextContainer *container = [YYTextContainer new];
    CGFloat widthConstraintMax = fScreenWidth - 34 - 100;
    if (self.report) {
        widthConstraintMax = fScreenWidth - 34 - 100 - 30;
    }
    container.size = CGSizeMake(widthConstraintMax, CGFLOAT_MAX);
    container.maximumNumberOfRows = 0;
    
    // 设置布局
    YYTextLayout *layout = [YYTextLayout layoutWithContainer:container text:text];
    self.lhChattxtLabel.textLayout = layout;
    self.lhChattxtLabel.size = layout.textBoundingSize;
    self.lhChattxtLabel.frame = modelFrame.lh_chatTextLabel_Frame;
    
    self.icon.x = self.lhChattxtLabel.x+6;
    self.icon.cy = self.lhChattxtLabel.cy;
    if (!self.modelFrame.model.isME) {
        _icon.image = Img(@"svga_xiaoxi_yuyin");
//        [self.fimgs lastObject];
    }else{
        _icon.image = Img(@"svga_xiaoxi_yuyin");
//        [self.imgs lastObject];
    }
    
    self.lhRedDotView.y = self.qiPaoView.y+1;
    self.lhRedDotView.x = CGRectGetMaxX(self.qiPaoView.frame)+6;
    if (self.modelFrame.model.isME) {
        self.lhRedDotView.hidden = YES;
    }else{
        if (!modelFrame.model.body.lhRedDotView) {
            self.lhRedDotView.hidden = NO;
        }else{
            self.lhRedDotView.hidden = YES;
        }
    }
}

- (void)miGoOpenURL:(NSURL *)url
{
    BOOL safariCompatible = [url.scheme isEqualToString:@"http"] || [url.scheme isEqualToString:@"https"];
    if (safariCompatible && [[UIApplication sharedApplication] canOpenURL:url]) {
        [[UIApplication sharedApplication] openURL:url];
    } else {

    }
}

- (void)miSpFunc:(NSURL *)url
{
    [self routerEventWithName:@"MiRoutEventURLSkip"
                     userInfo:@{@"url"   : url
                                }];
}

- (void)longPressRecognizer:(UILongPressGestureRecognizer *)recognizer
{
    if ([recognizer locationInView:self.qiPaoView].x>=0) {
        if ([recognizer locationInView:self.qiPaoView].x<=self.qiPaoView.w) {
            if ([recognizer locationInView:self.qiPaoView].y>=0) {
                if ([recognizer locationInView:self.qiPaoView].y<=self.qiPaoView.h) {
                    if ([self.longPressDelegate respondsToSelector:@selector(longPress:)]) {
                        [self.longPressDelegate longPress:recognizer];
                        return;
                    }
                }
            }
        }
    }
    if ([self.longPressDelegate respondsToSelector:@selector(pressOut:)]) {
        [self.longPressDelegate pressOut:recognizer];
    }
    
}

- (void)press:(UILongPressGestureRecognizer *)recognizer
{
    if ([recognizer locationInView:self.qiPaoView].x>=0) {
        if ([recognizer locationInView:self.qiPaoView].x<=self.qiPaoView.w) {
            if ([recognizer locationInView:self.qiPaoView].y>=0) {
                if ([recognizer locationInView:self.qiPaoView].y<=self.qiPaoView.h) {
                    if ([self.longPressDelegate respondsToSelector:@selector(press:)]) {
                        [self.longPressDelegate press:recognizer];
                        return;
                    }
                }
            }
        }
    }
    if ([self.longPressDelegate respondsToSelector:@selector(pressOut:)]) {
        [self.longPressDelegate pressOut:recognizer];
    }
}

#pragma mark - Getter and Setter
- (YYLabel *)lhChattxtLabel
{
    if (nil == _lhChattxtLabel) {
        _lhChattxtLabel = [YYLabel new];
        _lhChattxtLabel.ignoreCommonProperties = YES;
        _lhChattxtLabel.numberOfLines = 0;
        _lhChattxtLabel.font = Fnt(16);
        _lhChattxtLabel.textColor = Color(@"#000000");
    }
    return _lhChattxtLabel;
}

-(YYAnimatedImageView *)icon{
    if (!_icon) {
        _icon = [YYAnimatedImageView new];
        _icon.w = 22;
        _icon.h = 22;
        [self addSubview:_icon];
    }
    return _icon;
}

-(UIImageView *)lhRedDotView{
    if (nil == _lhRedDotView) {
        _lhRedDotView = [UIImageView new];
        _lhRedDotView.frame = CGRectMake(0, 0, 4, 4);
        _lhRedDotView.backgroundColor = [UIColor redColor];
        _lhRedDotView.corner = 2;
    }
    return _lhRedDotView;
}

@end

