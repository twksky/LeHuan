//
//  HorseRaceLampItemView.m
//  AFBrowser
//
//  Created by Apple on 2023/3/18.
//

#import "HorseRaceLampItemView.h"
#import "UIView+LampExtension.h"

@interface HorseRaceLampItemView ()<UITextViewDelegate>

@property (nonatomic,strong)UITextView *aTextView;
@property (nonatomic,strong)HorseRaceLampModel *itemModel;

@end

@implementation HorseRaceLampItemView

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        
        [self setUpUI];
    }
    return self;
}


- (instancetype)initWithFrame:(CGRect)frame model:(HorseRaceLampModel *)model
{
    self = [super initWithFrame:frame];
    if(self){
        
        _itemModel = model;
        
        [self setUpUI];
    }
    return self;
}

- (UITextView *)aTextView
{
    if(!_aTextView){
        _aTextView = [[UITextView alloc] init];
        _aTextView.backgroundColor = [UIColor clearColor];
        _aTextView.editable = NO;
        _aTextView.scrollEnabled = YES;
        _aTextView.delegate = self;
        _aTextView.selectable = YES; // 默认YES，如果为NO，会导致点击链接的文本无响应
        _aTextView.textColor = [UIColor whiteColor];
        _aTextView.font = [UIFont systemFontOfSize:14];
        
    }
    return _aTextView;
}



//- (NSString *)scrollText
//{
//    return @"一切以投资、理财、炒币、炒股等赚钱理由，要求加微信或下载其他软件，均为诈骗，请 立即举报";
//}

- (void)setUpUI
{
    [self addSubview:self.aTextView];
    
    CGFloat offsetX = (self.size.width-[self.itemModel widthForTitle])/2.0f;
    self.aTextView.frame = CGRectMake(offsetX, 0, [self.itemModel widthForTitle], self.size.height);
    
    self.aTextView.text = self.itemModel.title;
    
    [self setAttriText];
}


- (void)setAttriText
{
    NSString *string1 = @"一切以";
    NSString *string2 = @" 投资、理财、炒币、炒股 ";
    NSString *string3 = @"等赚钱理由，要求加微信或下载其他软件，均为诈骗，请";
    NSString *string4 = @" 立即举报";

    NSDictionary *commonAttr = @{
        NSFontAttributeName: [UIFont systemFontOfSize:14],
        NSForegroundColorAttributeName: [UIColor whiteColor],
    };
    
    NSDictionary *redAttr = @{
        NSFontAttributeName: [UIFont systemFontOfSize:14],
        NSForegroundColorAttributeName: [UIColor colorWithRed:216/255.0f green:57/255.0f blue:49/255.0f alpha:1.0f],
    };
    
    NSString *valueString1 = [[NSString stringWithFormat:@"reportString://%@",string4] stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLFragmentAllowedCharacterSet]];
    
    NSDictionary *blueAttr = @{
        NSFontAttributeName: [UIFont systemFontOfSize:14],
        NSForegroundColorAttributeName: [UIColor colorWithRed:100/255.0f green:37/255.0f blue:208/255.0f alpha:1.0f],
        NSLinkAttributeName:valueString1
    };
    
    NSMutableAttributedString *fullAs = [[NSMutableAttributedString alloc] initWithString:self.itemModel.title];
    
    [fullAs addAttributes:commonAttr range:[self.itemModel.title rangeOfString:string1]];
    [fullAs addAttributes:redAttr range:[self.itemModel.title rangeOfString:string2]];
    [fullAs addAttributes:commonAttr range:[self.itemModel.title rangeOfString:string3]];
    [fullAs addAttributes:blueAttr range:[self.itemModel.title rangeOfString:string4]];
   // [string1Attr appendAttributedString:string2Attr];
    //[string1Attr appendAttributedString:string3Attr];
   // [string1Attr appendAttributedString:string4Attr];
    
    self.aTextView.attributedText = fullAs;
}



#pragma mark - UITextViewDelegate
- (BOOL)textView:(UITextView *)textView shouldInteractWithURL:(nonnull NSURL *)URL inRange:(NSRange)characterRange interaction:(UITextItemInteraction)interaction  API_AVAILABLE(ios(10.0)){
   // return [self __clickTextView:textView shouldInteractWithURL:URL inRange:characterRange];
    if ([[URL scheme] isEqualToString:@"reportString"]){
        
        if(self.boardItemClick){
            self.boardItemClick(0);
        }
        
    }
    
}

@end
