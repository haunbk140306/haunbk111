class_name CaseData
extends RefCounted

const CLUES := {
	"appointment": ["Cuộc hẹn lúc 21:02", "Điện thoại gốc của Takeda: ‘Tôi đến lối sau nhà ga rồi. Tôi mang túi nâu.’ Mizuno trả lời: ‘Đợi tôi một chút.’ Tin nhắn xác nhận cuộc hẹn, chưa chứng minh ai gây án."],
	"original": ["47 giây bị cắt", "Bản gốc tại tiệm Aoki: Sasaki hỏi địa chỉ, được Takeda chỉ sang tòa bên cạnh rồi rời đi. Sau đó Takeda đợi một người mặc áo khoác tối màu. Góc khuất vụ án không nằm trong tầm camera."],
	"alibis": ["Hai ngoại phạm độc lập", "Cảnh sát đối chiếu: Sasaki xuất hiện liên tục ở quầy cửa hàng 21:03–21:09. Aoki xuất hiện liên tục ở quầy tiệm ảnh trong cùng thời gian. Bóng đen vào ngõ lúc 21:04, chạy ra lúc 21:07."],
	"screenshot": ["Lời hủy hẹn chưa được xác thực", "Mizuno đưa ảnh chụp tin nhắn ‘Tôi bận, không đến được’. Trên cuộc trò chuyện gốc trong điện thoại Takeda không có tin này. Đây là mâu thuẫn cần điều tra, không tự động chứng minh ảnh giả."],
	"route": ["Đường chạy và chiếc túi", "Hai camera được đồng bộ bằng xe vệ sinh chạy qua liên tiếp. Bóng đen mang túi nâu vào nhà xe. Mizuno bước ra sau đó, không áo khoác và không túi. Bản ghi liên tục không có người khác vào hoặc ra."],
	"exit": ["Nhà xe chỉ có một lối sử dụng", "Cảnh sát kiểm tra cửa sau: niêm phong cũ còn nguyên. Cửa sổ có song cố định. Bản ghi từ trước khi bóng đen vào cho thấy nhà xe không có người; không ai khác đi qua cửa."],
	"bag": ["Vật chứng trong tủ nhà xe", "Túi nâu được xác nhận thuộc về Takeda, áo khoác tối màu và tài liệu điều tra được tìm thấy trong tủ cuối nhà xe. Tài liệu nêu Mizuno phụ trách nội dung cho tài khoản từ thiện giả. Động cơ giải thích hành vi; camera và vật chứng xác định hành trình."]
}
const WITNESS_QUIZZES := {
	"aoki": [
		"camera_gap",
		"old_photo",
		"shared_source",
		"cropped_chart"
	],
	"sasaki": [
		"causal_claim",
		"discount_anchor",
		"selection_bias",
		"voice_clone"
	],
	"mizuno": [
		"charity_accounts",
		"otp_reverse",
		"message_gap",
		"citation_check"
	]
}
const TOTAL_QUESTIONS := 12
const REQUIRED_CORRECT := 8
const QUIZZES := {
	"camera_gap": {
		"question": "Nhóm lớp đăng tin Học viện sắp có học bổng, nhưng không ghi nguồn. Em nên làm gì?",
		"options": [
			"Đăng ký ngay theo đường link trong nhóm.",
			"Kiểm tra trên trang chính thức của Học viện.",
			"Chia sẻ trước để bạn bè khỏi bỏ lỡ."
		],
		"answer": 1,
		"explain": "Tin trong nhóm lớp vẫn cần kiểm tra lại. Hãy xem thông báo chính thức hoặc hỏi bộ phận phụ trách."
	},
	"old_photo": {
		"question": "Một ảnh chụp từ năm ngoái được đăng lại để nói về sự kiện hôm nay. Nhận định nào SAI?",
		"options": [
			"Ảnh cũ đủ chứng minh sự kiện hôm nay.",
			"Cần kiểm tra thời gian chụp ảnh.",
			"Ảnh thật vẫn có thể bị dùng sai chuyện."
		],
		"answer": 0,
		"explain": "Ảnh có thể là thật nhưng được dùng để kể sai sự việc. Cần kiểm tra cả thời gian và nội dung đi kèm."
	},
	"shared_source": {
		"question": "Ba trang mạng cùng đăng một tin, nhưng đều chép từ một người. Điều đó cho biết gì?",
		"options": [
			"Đã có ba nguồn xác nhận riêng.",
			"Tin đó chắc chắn sai.",
			"Chưa có ba nguồn kiểm tra độc lập."
		],
		"answer": 2,
		"explain": "Nhiều trang chép lại một tin không có nghĩa là tin đã được kiểm tra nhiều lần."
	},
	"cropped_chart": {
		"question": "AI viết bài và đưa ra một đường dẫn tài liệu. Khi mở ra, tài liệu không nói điều AI đã viết. Em nên làm gì?",
		"options": [
			"Tìm nguồn khác có nội dung phù hợp để kiểm tra.",
			"Giữ nguyên vì AI đã ghi đường dẫn.",
			"Chỉ bỏ đường dẫn, vẫn dùng thông tin đó."
		],
		"answer": 0,
		"explain": "Có đường dẫn chưa chắc đã có bằng chứng. Nguồn phải thực sự hỗ trợ thông tin được nêu."
	},
	"causal_claim": {
		"question": "Một bài đăng nói chính sách hỗ trợ sinh viên đã thay đổi, nhưng không dẫn thông báo. Cách kiểm tra nào tốt nhất?",
		"options": [
			"Đọc phần bình luận đông người nhất.",
			"Tìm thông báo của cơ quan có trách nhiệm.",
			"Tin người đăng vì họ có nhiều người theo dõi."
		],
		"answer": 1,
		"explain": "Thông tin về chính sách cần đối chiếu với cơ quan ban hành và thời điểm áp dụng."
	},
	"discount_anchor": {
		"question": "Khi chọn nhóm trưởng trong lớp, ý kiến nào thể hiện sự phân biệt giới?",
		"options": [
			"Chọn người biết sắp xếp công việc.",
			"Chọn người được các thành viên tin tưởng.",
			"Chỉ chọn nam vì nam luôn lãnh đạo tốt hơn."
		],
		"answer": 2,
		"explain": "Khả năng lãnh đạo không được quyết định chỉ bằng giới tính. Nên xét năng lực và trách nhiệm của từng người."
	},
	"selection_bias": {
		"question": "Một lớp có 20 bạn thích hoạt động tình nguyện. Có thể kết luận mọi sinh viên Học viện đều thích không?",
		"options": [
			"Chưa thể, vì mới hỏi một lớp.",
			"Có, vì các bạn cùng một trường.",
			"Có, vì 20 người là đủ đại diện."
		],
		"answer": 0,
		"explain": "Ý kiến của một lớp chưa đại diện cho toàn bộ sinh viên. Cần tìm hiểu thêm ở các nhóm khác."
	},
	"voice_clone": {
		"question": "Em nhận cuộc gọi có giọng giống bạn mình, yêu cầu chuyển tiền gấp. Em nên làm gì trước?",
		"options": [
			"Chuyển ngay vì đã nhận ra giọng.",
			"Gọi lại qua số quen thuộc để kiểm tra.",
			"Chuyển một ít để thử xem có đúng không."
		],
		"answer": 1,
		"explain": "Giọng nói có thể bị giả. Hãy chủ động liên hệ qua kênh đã biết trước khi chuyển tiền."
	},
	"charity_accounts": {
		"question": "Một nhóm quyên góp hỗ trợ phụ nữ vùng lũ chỉ đăng ảnh trao quà. Muốn biết tiền được dùng thế nào, em nên xem thêm gì?",
		"options": [
			"Số lượt thích của bài đăng.",
			"Số người nổi tiếng chia sẻ.",
			"Bảng thu chi và thông tin bàn giao."
		],
		"answer": 2,
		"explain": "Ảnh trao quà chưa cho biết đầy đủ số tiền đã nhận và đã chi. Cần đối chiếu thêm hồ sơ."
	},
	"otp_reverse": {
		"question": "Trang đăng ký học bổng yêu cầu mã OTP ngân hàng. Cách xử lý nào SAI?",
		"options": [
			"Dừng lại và hỏi nguồn chính thức.",
			"Gửi OTP vì trang có logo Học viện.",
			"Giữ kín OTP và mật khẩu."
		],
		"answer": 1,
		"explain": "Logo có thể bị sao chép. Không cung cấp OTP ngân hàng để đăng ký hoặc nhận học bổng."
	},
	"message_gap": {
		"question": "Một bạn góp ý rằng chính sách hỗ trợ phụ nữ còn điểm chưa rõ. Nên phản hồi thế nào?",
		"options": [
			"Trao đổi về điểm chưa rõ bằng thông tin cụ thể.",
			"Nói bạn ấy phản đối quyền lợi phụ nữ.",
			"Đăng tên bạn ấy để mọi người chỉ trích."
		],
		"answer": 0,
		"explain": "Góp ý một chính sách không tự có nghĩa là phản đối phụ nữ. Hãy bàn vào nội dung và bằng chứng."
	},
	"citation_check": {
		"question": "Một video 10 giây khiến em nghĩ một sinh viên có lỗi. Trước khi kết luận, điều gì cần làm nhất?",
		"options": [
			"Tin tiêu đề vì video đã có hình ảnh.",
			"Chọn theo ý kiến được nhiều lượt thích.",
			"Xem bản đầy đủ và kiểm tra chuyện đã xảy ra."
		],
		"answer": 2,
		"explain": "Video ngắn có thể thiếu phần quan trọng. Đừng vội kết tội khi chưa biết đủ sự việc."
	}
}
const OBJECTS := [
	{"id":"mori", "title":"Mori Kogoro", "pos":Vector2(480,288)},
	{"id":"phone", "title":"Vị trí điện thoại rơi", "pos":Vector2(1432,584)},
	{"id":"camera", "title":"Tiệm ảnh Aoki · Camera gốc", "pos":Vector2(1302,285)},
	{"id":"store", "title":"Cửa hàng · Kiểm tra ngoại phạm", "pos":Vector2(226,657)},
	{"id":"mizuno", "title":"Mizuno Ren · Cộng tác viên", "pos":Vector2(922,658)},
	{"id":"route", "title":"Camera đầu ngõ · Đường chạy", "pos":Vector2(1457,658)},
	{"id":"exit", "title":"Lối sau nhà xe · Niêm phong", "pos":Vector2(1508,847)},
	{"id":"garage", "title":"Nhà xe · Kiểm tra tủ", "pos":Vector2(1385,994)},
	{"id":"board", "title":"Mori · Bảng suy luận", "pos":Vector2(864,742)}
]
const GOALS := [
	["Nhận hồ sơ vụ án", "Gặp Mori trước quán cà phê, phía tây bắc.", "mori"],
	["Tiếng rung dưới tán cây", "Kiểm tra vị trí điện thoại rơi ở ngõ sau nhà ga.", "phone"],
	["Đoạn phim kết thúc quá sớm", "Tìm bản camera gốc tại tiệm ảnh Aoki.", "camera"],
	["Kiểm tra lời buộc tội", "Đối chiếu ngoại phạm tại cửa hàng tiện lợi.", "store"],
	["Người có cuộc hẹn", "Kiểm tra lời khai và ảnh tin nhắn của Mizuno.", "mizuno"],
	["Lần theo chiếc túi nâu", "Đối chiếu camera đầu ngõ bằng một sự kiện chung.", "route"],
	["Có lối ra nào khác?", "Kiểm tra phía sau nhà xe ở khu phố cũ.", "exit"],
	["Tìm vật chứng bị giấu", "Vào nhà xe và kiểm tra dãy tủ cuối phòng.", "garage"],
	["Ghép lại sự thật", "Trở lại bảng suy luận cùng Mori.", "board"],
	["Đừng để tin giả tiếp tục lan", "Đính chính bằng nguồn xác nhận và bảo vệ riêng tư.", "board"]
]
