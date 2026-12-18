require "open3"
require "timeout"
require "zlib"

class ScanPreview
  class Error < StandardError; end

  MAX_INPUT = 64 * 1024 * 1024
  MAX_OUTPUT = 80 * 1024 * 1024
  TIMEOUT_SECONDS = 20

  def self.scan?(name)
    name.match?(/\.(?:pnm|pbm|pgm|ppm)(?:\.gz)?\z/i)
  end

  def self.png(file, name)
    input = if name.downcase.end_with?(".gz")
      Zlib::GzipReader.new(file).read(MAX_INPUT + 1)
    else
      file.read(MAX_INPUT + 1)
    end
    raise Error, "scan is too large to preview; download the original instead" if input.bytesize > MAX_INPUT

    convert(input)
  rescue Zlib::Error, EOFError
    raise Error, "the compressed scan could not be decoded"
  end

  def self.convert(input)
    output = +"".b
    errors = +""
    Open3.popen3("pnmtopng", rlimit_cpu: 10, rlimit_as: 256 * 1024 * 1024) do |stdin, stdout, stderr, process|
      writer = Thread.new do
        begin
          stdin.binmode
          stdin.write(input)
        rescue Errno::EPIPE
          nil
        ensure
          stdin.close
        end
      end
      error_reader = Thread.new do
        while (chunk = stderr.read(4096))
          errors << chunk.byteslice(0, [ 4096 - errors.bytesize, 0 ].max)
        end
      end
      begin
        Timeout.timeout(TIMEOUT_SECONDS) do
          while (chunk = stdout.read(64 * 1024))
            output << chunk
            raise Error, "converted scan is too large to preview" if output.bytesize > MAX_OUTPUT
          end
          writer.value
          error_reader.value
          raise Error, "scan conversion failed: #{errors.strip}" unless process.value.success?
        end
      rescue Timeout::Error
        raise Error, "scan conversion timed out"
      ensure
        begin
          Process.kill("KILL", process.pid) if process.alive?
        rescue Errno::ESRCH
          nil
        end
        writer.join
        error_reader.join
        process.value
      end
    end
    output
  rescue Errno::ENOENT
    raise Error, "pnmtopng is not installed"
  end
  private_class_method :convert
end
