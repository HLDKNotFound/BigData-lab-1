import org.apache.hadoop.conf.Configuration
import org.apache.hadoop.fs.Path
import org.apache.hadoop.io.{IntWritable, LongWritable, Text}
import org.apache.hadoop.mapreduce.{Job, Mapper, Reducer}
import org.apache.hadoop.mapreduce.lib.input.FileInputFormat
import org.apache.hadoop.mapreduce.lib.output.FileOutputFormat
import java.lang.Iterable
import scala.collection.JavaConverters._

// Mapper: Input là <Offset, Dòng text> -> Output là <Ký tự đầu, 1>
class WordMapper extends Mapper[LongWritable, Text, Text, IntWritable] {
  
  val one = new IntWritable(1)
  val outKey = new Text()
  // Các ký tự cần lọc
  val validLetters = Set('f', 'i', 't', 'h', 'c', 'm', 'u', 's')

  override def map(key: LongWritable, value: Text, context: Mapper[LongWritable, Text, Text, IntWritable]#Context): Unit = {
    // 1. Chuyển dòng text sang String
    val line = value.toString
    
    // 2. Cắt dòng thành mảng các từ (tách bằng khoảng trắng)
    val words = line.split("\\s+")
    
    // 3. Lặp qua từng từ
    for (word <- words) {
      if (word.nonEmpty) {
        // Lấy ký tự đầu và chuyển về chữ thường
        val firstChar = word.charAt(0).toLower
        
        // Kiểm tra xem có nằm trong danh sách yêu cầu không
        if (validLetters.contains(firstChar)) {
          outKey.set(firstChar.toString)
          context.write(outKey, one)
        }
      }
    }
  }
}

// Reducer: Input là <Ký tự, List[1, 1, ...]> -> Output là <Ký tự, Tổng>
class WordReducer extends Reducer[Text, IntWritable, Text, IntWritable] {

  override def reduce(key: Text, values: Iterable[IntWritable], context: Reducer[Text, IntWritable, Text, IntWritable]#Context): Unit = {
    // Dùng JavaConverters để chuyển Iterable của Java sang Scala để tính tổng dễ hơn
    val sum = values.asScala.map(_.get()).sum
    context.write(key, new IntWritable(sum))
  }
}

object WordCount {
  def main(args: Array[String]): Unit = {
    if (args.length != 2) {
      System.err.println("Usage: WordCount <input path> <output path>")
      System.exit(-1)
    }

    val conf = new Configuration()
    val job = Job.getInstance(conf, "Word Count HCMUS")

    // Quan trọng: Để Hadoop tìm thấy file jar chứa class này
    job.setJarByClass(WordCount.getClass)
    
    job.setMapperClass(classOf[WordMapper])
    job.setReducerClass(classOf[WordReducer])

    job.setOutputKeyClass(classOf[Text])
    job.setOutputValueClass(classOf[IntWritable])

    FileInputFormat.addInputPath(job, new Path(args(0)))
    FileOutputFormat.setOutputPath(job, new Path(args(1)))

    System.exit(if (job.waitForCompletion(true)) 0 else 1)
  }
}