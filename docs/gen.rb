require "json"
require 'date'
require 'fileutils'

FILENAME = ARGV[0]
J = JSON.parse(File.read(FILENAME))

puts "Parse #{FILENAME}, date: #{J['date']}, arch: #{J['arch']}"

def history_data
	dir = File.dirname(FILENAME)
	arch = J['arch']
	pattern = File.join(dir, "*.js")
	current_date = Date.parse(J['date'])

	jsons = Dir.glob(pattern).map do |file|
	  if file != FILENAME
	    data = JSON.parse(File.read(file))
	    file_date = Date.parse(data['date'])
	    file_arch = data['arch']
	    if file_arch == arch && file_date < current_date && J['uname-name'] && J['uname-name'] == data['uname-name']
	    	data
	    end
	  end
	end.compact

	jsons.sort_by! do |j|
	  Date.parse(j['date'])
	end.reverse!

	jsons
end

HISTORY = history_data
puts "Found history data: #{HISTORY.map { |j| j['date'] }.inspect}"

class Gen
	def initialize(j)
		@j = j
    @tests = j['tests']
    @langs = j['langs']
    @runs_prod = []
    @runs_all = []
    j['runs'].each do |k, v|
      if v == "prod"
        @runs_prod << k
      end
      if v != "pgo_gen"
        @runs_all << k
      end
    end

    if @j["#{@tests[0]}-runtime"].size != @runs_all.size
      @runs_prod &= @j["#{@tests[0]}-runtime"].keys
      @runs_all &= @j["#{@tests[0]}-runtime"].keys
    end

    calc_anchors
  end

  def all_langs
    @langs.map { |l| _to_lang(l) } 
  end

  def check_missing
    bad = 0
    @tests.each do |test|
      @runs_all.each do |run|
        ["#{test}-runtime", "#{test}-mem-mb"].each do |key|
          if !@j[key][run] || @j[key][run].is_a?(String)
            puts "ERROR MISSING #{key.inspect}:#{run.inspect}"
            bad += 1
          end
        end
      end
    end
    if bad > 0
      puts "ERROR: results file(#{FILENAME}) contain errors described above, usually this means that test is crashed and need to edit this line manually or rerun"
      exit 1
    end
  end

  def runtime_table(runs = @runs_prod)
    t = main_table('runtime', runs)
    t[:description] = <<-DESC
    This table compares pure execution time in seconds for each benchmark across all languages. Lower is better.<br>
    <br>
    <strong>Important:</strong> The reported time represents <strong>pure benchmark execution time only</strong>. For JIT-based languages (Java, C#, JavaScript, Julia), a dedicated warmup phase was performed before timing to ensure fair comparison and eliminate JIT compilation overhead from measurements.<br>
    <br>
    <strong>Matmul::Single</strong> - single-threaded naive matrix multiplication.<br>
    <strong>Matmul::T4/T8/T16</strong> - multi-threaded versions (4/8/16 threads).<br>
    <br>
    Heatmap visualization: greener = faster, redder = slower (relative performance within each benchmark), black = incomparable.
    DESC

    t
  end

  def calc_anchors
    fast_runs = %w{C/Gcc C++/G++ Rust Zig D/LDC Crystal}

    h = {}

    @tests.each do |test|
      min = 100000000
      max = -10000000
      fast = []
      all = []

      @runs_all.each do |run|
        r = @j["#{test}-runtime"][run]
        max = r if r > max
        min = r if r < min
        fast << r if fast_runs.include?(run)
        all << r
      end

      avg = all.sum.fdiv(all.size)
      fast_r = fast.sum.fdiv(fast.size)
      h[test] = {min: min.round(3), fast: fast_r.round(3), avg: avg.round(3), max: max.round(3)}
    end
    @anchors = h
  end

  def performance(test_name, v)
    a = @anchors[test_name]
    if v <= a[:min]
          100.0
        elsif v <= a[:fast]
          100 - ((v - a[:min]) / (a[:fast] - a[:min])) * 10
        elsif v <= a[:avg]
          90 - ((v - a[:fast]) / (a[:avg] - a[:fast])) * 40
        else
          if v >= a[:max] * 0.99
            0.0
          else
            ratio = (v - a[:avg]) / (a[:max] - a[:avg])
            50 - 50 * ratio
          end
        end
  end

  def runtime_table_rel(runs = @runs_prod)
    t = main_table('runtime', runs)
    m = t[:map]
    new_m = []
    
    summaries = Array.new(runs.size, 0.0)
    m.each_with_index do |line, i|
      test_name = t[:left_header][i]
      j = 0
      d = line.map do |v|
        point = performance(test_name, v)
        summaries[j] += point
        j += 1
        point
      end
      new_m << d.map { |v| v.round(1) }
    end

    t[:map] = new_m
    t[:summary] = {
      "desc": "Average",
      "data": summaries.map { |v| (v / @tests.size).round(1) }
    }
    t[:description] = <<-DESC
This table shows normalized runtime performance rankings from 0 to 100 for each benchmark.<br>
<br>
<strong>Scoring Formula:</strong><br>
• <strong>100 points</strong> - fastest implementation in the test<br>
• <strong>90 points</strong> - average performance of fast languages (C, C++, Rust, Crystal, Zig)<br>
• <strong>50 points</strong> - average performance of all languages<br>
• Scores between these points are linearly interpolated<br>
• Scores below 50 decrease hyperbolically toward 0 for very slow implementations<br>
<br>
<strong>Average</strong> shows the average score across all tests, also from 0 to 100.<br>
<br>
This normalization method helps mitigate outlier issues where:<br>
• One language might have a single poor result due to a bug<br>
• One language might use an extremely optimized library and outperform others significantly<br>
DESC
    t
  end

  def runtime_table_by_best_run
    t = runtime_table _best_lang_run.values
    t[:description] += "<br><strong>Only fastest configurations for each language are included.</strong>"
    t
  end

  def runtime_table_by_best_run_rel
    t = runtime_table_rel(_best_lang_run.values)
    t[:description] += "<br><strong>Only fastest configurations for each language are included.</strong>"
    t
  end

  def memory_table(runs = @runs_prod)
    t = main_table('mem-mb', runs)
    t[:description] = <<-DESC
This table shows peak RSS (Resident Set Size) memory usage in megabytes for each test across all languages. Lower is better. The bottom row shows average RSS per language.<br>
<br>
Heatmap: greener = faster, redder = slower. 
    DESC
    t
  end

  def memory_table_by_best_run
    t = memory_table _best_lang_run.values
    t[:description] += "<br><strong>Only fastest configurations for each language are included.</strong>"
    t
  end

  def main_table(field, runs = @runs_prod)
    summaries = Array.new(runs.size, 0.0)

    m = @tests.map do |test|
      i = -1
      runs.map do |run|
        i += 1

        if @j["#{test}-#{field}"][run]
          v = @j["#{test}-#{field}"][run]
          summaries[i] += v
          format_float v
        else
          nil
        end        
      end
    end

    summary = {}
    if field == 'runtime'
      summary['desc'] = "Summary"
      summary['data'] = summaries.map { |v| format_float v }
    else
      summary['desc'] = "Average"
      summary['data'] = summaries.map { |s| s / @tests.size }.map { |v| format_float v }
    end

    knows_bads = [
    ]

    bads = Hash.new { |h, k| h[k] = [] } 

    @tests.each_with_index do |test, tindex|
      runs.each_with_index do |run, index|
        if knows_bads.include?([_lang_for(run), test])
          bads[tindex] << index
        end
      end
    end

    res = {map: m, up_header: runs, left_header: @tests, summary: summary, lang: :up, first_row: "Test"}
    res[:bads] = bads unless bads.empty?
    res
  end

  def source
    sum_bcf = 0.0
    sum_lines = 0

    @langs.each do |lang|
      sz = @j["source-size-kb"][lang]
      gsz = @j["source-gzip-size-kb"][lang]
      sum_bcf += sz / gsz.to_f
      sum_lines += @j["source-lines-count"][lang]
    end

    avg_bcf = sum_bcf / @langs.size.to_f
    avg_lines = sum_lines / @langs.size.to_f

    m = []
    @langs.each do |lang|
      sz = @j["source-size-kb"][lang]
      gsz = @j["source-gzip-size-kb"][lang]
      lines = @j["source-lines-count"][lang]
      bcf = sz / gsz.to_f / avg_bcf
      lcf = lines / avg_lines
      cf = bcf * (lcf ** 1)
      pc = -((cf - 1.0) * 100).round(1)

      m << [_to_lang(lang), sz.round(1), gsz.round(1), lines, (sz / gsz.to_f).round(2), bcf.round(3), lcf.round(3), cf.round(3), pc]
    end

    m.sort_by! { |arr| -arr[-1] }

    left_header = m.map { |arr| arr[0] }
    m.each_with_index { |arr, index| arr.shift }
    
    desc = <<-DESC
This table compares how concisely different programming languages express the same program.
<br><br>
• <strong>Size</strong> = source size with stripped lines<br>
• <strong>Gzip Size</strong> = gzipped Size<br>
• <strong>Boilerplate</strong> = size / gzip - lower means less redundant code<br>
• <strong>Boilerplate vs Avg</strong> = relative to average language (1.0 = average)<br>
• <strong>Lines vs Avg</strong> = line count relative to average (1.0 = average)<br>
• <strong>Expressiveness Score</strong> = (Boilerplate vs Avg) * (Lines vs Avg) - lower is better<br>
• <strong>Expressiveness vs Avg, %</strong> = how much better/worse than average language.<br>
<br><br>
    DESC

    {map: m, up_header: ["Size, kb", "Gzip Size, kb", "Lines Count", "Boilerplate", "Boilerplate vs Avg", "Lines vs Avg", "Expressiveness Score", "Expressiveness vs Avg, %"], left_header: left_header, lang: :left, description: desc, first_row: "Lang"}
  end

  def versions
    left_header = []
    arr = @j['version'].map do |run, ver|
      if @runs_prod.include?(run)
        left_header << run
        [ver]
      end
    end.compact
    {map: arr, left_header: left_header, up_header: ["Version"], lang: :left, first_row: "Run"}
  end

  def compile(runs = @runs_prod)
    m = []
    runs.each do |run|
      a = []
      unless @j["build-cmd"][run] == "true"
        a << run
        a << format_float(@j['compile-time-cold'][run])
        a << format_float(@j['compile-usertime-cold'][run])
        a << format_float(@j['compile-systemtime-cold'][run])
        a << format_float(@j['compile-memory-cold'][run])
        a << format_float(@j['compile-time-incremental'][run])
        a << format_float(@j['compile-usertime-incremental'][run])
        a << format_float(@j['compile-systemtime-incremental'][run])
        a << format_float(@j['compile-memory-incremental'][run])
        a << format_float(@j['binary-size-kb'][run] / 1024.0)
        m << a
      end
    end

    m.sort_by! do |line|
      line[1]
    end

    m2 = []
    left_header = []
    m.each do |line|
      m2 << line[1..-1]
      left_header << line[0]
    end

    desc = <<-DESC
    Shows project compilation/build times IN PRODUCTION MODE<br><br>

    Build performance metrics (lower = better)<br><br>
    <b>Cold</b> - clean full build (deps fetch excluded)<br>
    <b>Inc</b> - incremental build (1 file changed)<br><br>
    <b>WallTime</b> - real elapsed time, seconds<br>
    <b>UserTime</b> - CPU user time, seconds<br>
    <b>SysTime</b> - CPU kernel time, seconds (I/O, syscalls)<br>
    <b>RSS</b> - peak memory usage, Mb<br>
    <b>Binary size</b> - output size, Mb<br><br>

    <strong>Tips:</strong><br>
    • WallTime - time you're waiting<br>
    • If UserTime >> WallTime - build uses parallel compilation (good!)<br>
    • If UserTime == WallTime - build is mostly single-threaded<br>
    • If SysTime is high - likely I/O or network activity<br>

    <br>
    Note on UserTime: in some cases it may be inaccurate because of fork-like build systems (C#, F#).
    DESC

    header = [
      "Cold WallTime, s", "Cold UserTime, s", "Cold SysTime, s", "Cold RSS, Mb", 
      "Inc WallTime, s", "Inc UserTime, s", "Inc SysTime, s", "Inc RSS, Mb",
      "Binary size, Mb"
    ]
    {map: m2, left_header: left_header, up_header: header, lang: :left, first_row: "Run", description: desc}
  end

  def compile_by_lang
    t = compile(_best_lang_run.values)
    t[:description] += "<br><strong>Only fastest configurations for each language are included.</strong>"
    t
  end

  def format_float(v)
    if v.abs >= 1000
      v.to_i
    elsif v.abs >= 100
      v.round(1)
    elsif v.abs >= 1
      v.round(2)
    else
      v.round(3)
    end
  end

  def _vert(matrix, index)
    res = []
    matrix.each { |line| res << line[index] }
    res
  end

  def main_legend
    legend_count = 3

    a = runtime_table_by_best_run_rel
    summary = a[:summary][:data]
    up_header = a[:up_header]
    totals = up_header.zip(summary)
                .sort_by { |name, score| -score }
                .map { |name, score| [name, "#{score} pts"] }

    b = lang_rank
    runtimes = _vert(b[:map], b[:up_header].index("Runtime, s")).map { |s| s =~ /([0-9\.]+)/; $1.to_f.round(1) }
    runtime = b[:left_header].zip(runtimes).sort_by { |lang, runtime| runtime }.map { |a, v| [a, "#{v}s"] }

    wins = _vert(b[:map], b[:up_header].index("Wins Count")).map { |s| s =~ /([0-9\.]+)/; $1.to_i }
    wins = b[:left_header].zip(wins).sort_by { |lang, win| -win }.map { |a, v| [a, "#{v}"] }

    ct = _vert(b[:map], b[:up_header].index("Cold WallTime, s")).map { |s| s =~ /([0-9\.]+)/; $1 == nil ? 100000 : $1.to_f.round(1) }
    ct = b[:left_header].zip(ct).sort_by { |lang, v| v }.map { |a, v| [a, "#{v}s"] }

    exp = _vert(b[:map], b[:up_header].index("Expressiveness")).map { |s| s =~ /([\-0-9\.]+)/; $1.to_f.round(1) }
    exp = b[:left_header].zip(exp).sort_by { |lang, v| -v }.map { |a, v| [a, "#{v}%"] }

    {
      total: totals[0...legend_count],
      runtime: runtime[0...legend_count],
      wins: wins[0...legend_count],
      compile_time: ct[0...legend_count],
      expressiveness: exp[0...legend_count]
    }
  end

  def awards
    r, up_header = _lang_ranks

    m = []
    r2 = r.sort_by { |k, v| v[1] }
    left_header = []

    get_values = ->(index) { res = []; r2.each { |lang, data| res << [lang, data[index]] }; res }
    v3 = up_header.size.times.map do |index|
      get_values[index]
    end

    r2.each do |lang, data|
      left_header << lang

      data.each_with_index do |d, index|
        next if index == 0
        values = v3[index]
        values = if (up_header[index] == "Wins Count" || up_header[index] == "Expressiveness" || up_header[index] == "Runtime Score")
          values.sort_by { |(a, b)| b == '-' ? -1000000 : -b }
        else 
          values.sort_by { |(a, b)| b == '-' ? 1000000 : b }
        end
        best = values[0][1]

        v = if up_header[index] == "Wins Count"
          ((d / best.to_f) * 100).round(1)
        elsif up_header[index] == "Looses Count"
          best = values[-1][1]
          d = (best - d)
          ((d / best.to_f) * 100).round(1)
        elsif up_header[index] == "Expressiveness"
          best = values[0][1] - values[-1][1]
          d -= values[-1][1]
          ((d / best.to_f) * 100).round(1)
        elsif up_header[index] == "Runtime Score"
          ((d / best.to_f) * 100).round(1)
        elsif up_header[index] == "Compile Time Inc, s" || up_header[index] == "Compile Memory Inc, Mb"
          if d == '-'
            100
          else
            ((best / d.to_f) * 100).round(1)
          end
        else
          ((best / d.to_f) * 100).round(1)
        end

        data[index] = if values[0][0] == lang
          %Q{<span class="value_badge gold">#{v} / 100</span>}
        elsif values[1][0] == lang
          %Q{<span class="value_badge silver">#{v} / 100</span>}
        elsif values[2][0] == lang
          %Q{<span class="value_badge bronze">#{v} / 100</span>}
        else
          "#{v} / 100"
        end
      end

      m << data
    end

    up_header = ["Best Config", "Runtime", "Runtime Score", "Memory", "Wins", "Looses", "Compile Time", "Compile Memory", "Binary Size", "Expressiveness", "Total", "Award"]
    weights = [                  0.2,      0.3,             0.2,      0.1,     0.02,    0.1,            0.02,              0.01,          0.05,         ]
    unless weights.sum == 1.0
      raise "Bad weights #{weights.inspect} #{weights.sum}"
    end

    totals = []
    m.each_with_index do |arr, index|
      sum = 0.0
      weights.each_with_index do |w, i|
        v = arr[i + 1]
        v =~ /([\-0-9\.]*?) \/ 100/
        sum += $1.to_f * w
      end
      totals << [index, sum.round(1)]
    end

    totals2 = totals.sort_by { |(a, b)| -b }
    m.each_with_index do |arr, index|
      v = totals[index][1]
      arr << if totals2[0][0] == index
        %Q{<span class="value_badge gold">#{v} / 100</span>}
      elsif totals2[1][0] == index
        %Q{<span class="value_badge silver">#{v} / 100</span>}
      elsif totals2[2][0] == index
        %Q{<span class="value_badge bronze">#{v} / 100</span>}
      else
        "#{v} / 100"
      end
    end

    m.each_with_index do |arr, index|
      arr << _star_str(_assign_stars(totals.map { |t| 100 - t[1] })[index])
    end

    m2 = []
    left_header2 = []
    totals2.each { |(i, _)| m2 << m[i]; left_header2 << left_header[i] }

    puts "Totals: #{totals.each_with_index.map { |t, i| [left_header[i], t[1]] }.inspect}"

    formula = weights.each_with_index.map { |w, i| "#{up_header[i + 1]}(#{(w * 100).round(1)})%" } * " + "

    desc = <<-DESC
Summary language score<br><br>
<strong>Legend:</strong> <span class="value_badge gold">1st</span> <span class="value_badge silver">2nd</span> <span class="value_badge bronze">3rd</span><br><br>
<strong>Only fastest configurations for each language are included.</strong><br><br>

<strong>Metrics (scaled to 0–100, where 100 = best):</strong><br>
• <strong>Runtime, s</strong> – Total execution time in seconds scaled.<br>
• <strong>Runtime Score</strong> – Points awarded for runtime performance scaled.<br>
• <strong>Memory</strong> – Score based on average memory usage (AvgMemory).<br>
• <strong>Wins</strong> – Score based on number of benchmark wins (Wins Count).<br>
• <strong>Looses</strong> – Score based on avoidance of worst performances (Looses Count).<br>
• <strong>Compile Time</strong> – Score based on incremental compilation time (Compile Time Inc).<br>
• <strong>Compile Memory</strong> – Score based on compilation memory usage (Compile Memory Inc).<br>
• <strong>Binary Size</strong> – Score based on compiled binary size (Binary Size).<br>
• <strong>Expressiveness</strong> – Score based on language expressiveness.<br>
• <strong>Total</strong> = weighted average = #{formula}<br><br>
DESC
    {map: m2, up_header: up_header, lang: :left, description: desc, left_header: left_header2, first_row: "Lang"}
  end

  def lang_rank
    r, up_header = _lang_ranks

    m = []
    r2 = r.sort_by { |k, v| v[1] }
    left_header = []


    get_values = ->(index) { res = []; r2.each { |lang, data| res << [lang, data[index]] }; res }
    v3 = up_header.size.times.map do |index|
      get_values[index]
    end

    r2.each do |lang, data|
      left_header << lang

      data.each_with_index do |d, index|
        next if index == 0
        values = v3[index]
        values = if (up_header[index] == "Wins Count" || up_header[index] == "Expressiveness"|| up_header[index] == "Runtime Score")
          values.sort_by { |(a, b)| b == '-' ? -1000000 : -b }
        else 
          values.sort_by { |(a, b)| b == '-' ? 1000000 : b }
        end

        data[index] = if values[0][0] == lang
          %Q{<span class="value_badge gold">#{d}</span>}
        elsif values[1][0] == lang
          %Q{<span class="value_badge silver">#{d}</span>}
        elsif values[2][0] == lang
          %Q{<span class="value_badge bronze">#{d}</span>}
        else
          d.to_s
        end
      end

      m << data
    end

    desc = <<-DESC
Summary language rankings<br><br>
Legend: <span class="value_badge gold">1st</span> <span class="value_badge silver">2nd</span> <span class="value_badge bronze">3rd</span><br><br>
<strong>Only fastest configurations for each language are included.</strong><br><br>
<strong>Metrics Explained:</strong><br>
• <strong>Runtime, s</strong> – Total execution time in seconds (lower is better).<br>
• <strong>Runtime Score</strong> – Points awarded for runtime performance (0–100, higher is better).<br>
• <strong>AvgMemory, Mb</strong> – Average memory usage across all benchmarks in megabytes (lower is better).<br>
• <strong>Wins Count</strong> – Number of benchmarks (out of #{@tests.size}) where the language performed best.<br>
• <strong>Looses Count</strong> – Number of benchmarks (out of #{@tests.size}) where the language performed worst.<br>
• <strong>Compile Time Inc, s</strong> – Incremental compilation time in seconds (lower is better).<br>
• <strong>Compile Memory Inc, Mb</strong> – Memory used during compilation in megabytes (lower is better).<br>
• <strong>Binary Size, Mb</strong> – Size of the compiled binary in megabytes (lower is better).<br>
• <strong>Expressiveness</strong> – Expressiveness score as a percentage relative to the average (higher is better).
DESC
    {map: m, up_header: up_header, lang: :left, description: desc, left_header: left_header, first_row: "Lang"}
  end

  def test_rank(field)
    left_header = @tests
    up_header = %w{1th 2th 3th worst}.map { |order| ["#{order}"] } .flatten
    m = []
    @tests.each do |test|
      d = @runs_prod.map do |run|
        [run, (@j["#{test}-#{field}"][run])]
      end.sort_by { |(a, b)| b }

      best = d[0]

      m << [0, 1, 2, -1].map do |i|
        v = d[i][1] / best[1]
        v = if v < 1.01
          v = "1"
        elsif v < 1.1
          v.round(2)
        else
          v.round(1)
        end
        v_str = i == 0 ? "" : " [#{v}x]"
        %Q{<span class="language-badge lang_#{_lang_for(d[i][0])}">#{d[i][0]}#{v_str}</span>}
      end.flatten
    end
    desc = <<-DESC
    DESC
    {map: m, left_header: left_header, up_header: up_header, description: desc, first_row: "Test", lang: :no}
  end

  def _lang_ranks
    result = Hash.new { |h, k| h[k] = [] }
    up_header = []

    runs = _best_lang_run.values
    up_header << "Best Config"
    runs.each do |run|
      result[_lang_for run] << run
    end

    h = Hash.new(0.0)
    runs.each do |run|
      @tests.each do |test|
        h[run] += @j["#{test}-runtime"][run]
      end
    end
    min_runtime = h.min_by { |k, v| v }[1]

    up_header << "Runtime, s"
    h.each do |run, runtime|
      result[_lang_for run] << format_float(runtime)
    end

    up_header << "Runtime Score"
    rtrel = runtime_table_rel
    h.each do |run, runtime|
      i = rtrel[:up_header].index(run)
      s = 0.0
      rtrel[:map].each do |line|
        s += line[i]
      end
      s /= rtrel[:left_header].size
      result[_lang_for run] << format_float(s)
    end

    h = Hash.new(0.0)
    runs.each do |run|
      @tests.each do |test|
        h[run] += @j["#{test}-mem-mb"][run]
      end
    end
    h2 = {}
    h.each { |k, v| h2[k] = v / @tests.size.to_f }
    h = h2

    min_memory = h.min_by { |k, v| v }[1]

    up_header << "AvgMemory, Mb"
    h.each do |run, mem|
      result[_lang_for run] << format_float(mem)
    end

    wins = Hash.new(0)
    looses = Hash.new(0)
    @tests.each do |test|
      best = 1000000000.0
      worst = -best
      runs.each do |run|
        v = @j["#{test}-runtime"][run]
        if v < best
          best = v
        elsif v > worst
          worst = v
        end
      end
      runs.each do |run|
        v = @j["#{test}-runtime"][run]
        if (v-best).abs < 0.000001
          wins[run] += 1
        end
        if (v-worst).abs < 0.000001
          looses[run] += 1
        end
      end
    end

    up_header << "Wins Count"
    up_header << "Looses Count"
    runs.each do |run|
      result[_lang_for run] << wins[run] || 0
      result[_lang_for run] << looses[run] || 0
    end

    h = Hash.new(0.0)
    runs.each do |run|
      h[run] = @j['compile-time-cold'][run]
    end
    min = h.min_by { |k, v| v }[1]

    up_header << "Cold WallTime, s"
    runs.each do |run|
      unless @j["build-cmd"][run] == "true"
        result[_lang_for run] << format_float(@j['compile-time-cold'][run])
      else
        result[_lang_for run] << '-'
      end
    end

    h = Hash.new(0.0)
    runs.each do |run|
      h[run] = @j['compile-memory-cold'][run]
    end
    min = h.min_by { |k, v| v }[1]

    up_header << "Cold RSS, Mb"
    runs.each do |run|
      unless @j["build-cmd"][run] == "true"
        result[_lang_for run] << format_float(@j['compile-memory-cold'][run])
      else
        result[_lang_for run] << '-'
      end
    end

    h = Hash.new(0.0)
    runs.each do |run|
      h[run] = @j['binary-size-kb'][run] / 1024.0
    end
    min = h.min_by { |k, v| v }[1]

    up_header << "Binary Size, Mb"
    runs.each do |run|
      result[_lang_for run] << format_float(@j['binary-size-kb'][run] / 1024.0)
    end

    up_header << "Expressiveness"
    s = source
    runs.each do |run|
      left_index = s[:left_header].index(_to_lang run)
      up_index = s[:up_header].index("Expressiveness vs Avg, %")
      result[_lang_for run] << s[:map][left_index][up_index]
    end

    [result, up_header]
  end

  def custom_json(data, max_depth = 2, current_depth = 0)
    if current_depth >= max_depth || !data.is_a?(Hash)
      return data.to_json
    end
    
    indent = "  " * current_depth
    next_indent = "  " * (current_depth + 1)
    
    json = "{\n"
    data.each_with_index do |(key, value), index|
      json << "#{next_indent}\"#{key}\": "
      if value.is_a?(Hash) && current_depth < max_depth - 1
        json << custom_json(value, max_depth, current_depth + 1)
      else
        json << value.to_json
      end
      json << ",\n" unless index == data.size - 1
    end
    json << "\n#{indent}}"
    json
  end

  def generate
    File.open("data.js", 'w') do |f|
      f.write("var Data = ")
      f.write(custom_json(to_h, 3))
      f.write(";")
    end
  end

  def hacking(key = 'runtime')
    res = {}
    @langs.each do |lang|
      runs = @runs_all.select { |run| _lang_for(run) == lang }
      next if runs.empty?
      res[lang] = main_table(key, runs)
      desc = <<-DESC
This table shows special "hacked" configurations - excluded from official rankings. <br>
Shows how optimization flags affect performance. <br>
Hacked configs marked with <strong>-Hack</strong> suffix.<br><br>
DESC

      runs.each do |run|
        desc += "• <strong>#{!@runs_prod.include?(run) ? run + "-Hack" : run}</strong> - #{@j['build-cmd'][run]}; #{@j['run-cmd'] ? @j['run-cmd'][run] : ""}<br>"
      end

      res[lang][:up_header].map! do |run|
        unless @runs_prod.include?(run)
          run + "-Hack"
        else
          run
        end
      end

      res[lang][:description] = desc
    end

    res
  end

  def hacking_data(field)
    runs = @runs_all
    summaries = Array.new(runs.size, 0.0)

    m = @tests.map do |test|
      i = -1
      runs.map do |run|
        i += 1

        if @j["#{test}-#{field}"][run]
          v = @j["#{test}-#{field}"][run]
          summaries[i] += v
          format_float v
        else
          nil
        end        
      end
    end

    summary = {}
    if field == 'runtime'
      summary['desc'] = "Summary"
      summary['data'] = summaries.map { |v| format_float v }
    else
      summary['desc'] = "Average"
      summary['data'] = summaries.map { |s| s / @tests.size }.map { |v| format_float v }
    end

    {up_header: runs, summary: summary}
  end

  def hacking_data_rtscore
    t = runtime_table_rel(@runs_all)
    t.delete(:map)
    t.delete(:description)
    t.delete(:left_header)
    t.delete(:lang)
    t.delete(:first_row)
    t
  end

  def history(runs = @runs_prod)
    res = {}

    runs.each do |run|
      runtime = 0.0
      mem = 0.0
      cnt = 0

      @tests.each do |test|
        runtime += @j["#{test}-runtime"][run]
        mem += @j["#{test}-mem-mb"][run]
        cnt += 1
      end

      res[_lang_for(run)] ||= {}
      res[_lang_for(run)][run] = [[@j['date'], format_float(runtime), format_float(mem / @tests.size), format_float(@j["compile-time-cold"][run]), format_float(@j["compile-time-incremental"][run])]]

      hist_log = []
      HISTORY.each do |hj|
        runtime2 = 0.0
        mem2 = 0.0

        use_old_cnt = 0
        @tests.each do |test|
          if (rt = hj["#{test}-runtime"]) && rt[run]
            runtime2 += rt[run]
            mem2 += hj["#{test}-mem-mb"][run]
          else
            use_old_cnt += 1
            runtime2 += @j["#{test}-runtime"][run]
            mem2 += @j["#{test}-mem-mb"][run]
          end
        end

        if use_old_cnt < 10
          res[_lang_for(run)][run].unshift [hj['date'], format_float(runtime2), format_float(mem2 / @tests.size), format_float(hj["compile-time-cold"][run]), format_float(hj["compile-time-incremental"][run])]
        end
      end
      puts "History for #{run}: #{res[_lang_for(run)][run].map &:first}"
    end


    res
  end

  def prev_diff
    hist = nil

    HISTORY.each do |hj|
      cnt = 0
      @runs_prod.each do |run|
        @tests.each do |test|
          if (rt = hj["#{test}-runtime"]) && rt[run]
            cnt += 1
          end
        end
      end

      puts "Diff try version #{hj['date']}"
      if cnt > (@tests.size * @runs_prod.size * 0.8)
        hist = hj
        break
      end
    end

    return unless hist
    field = 'runtime'

    sums = Array.new(@runs_prod.size, 0.0)

    m = @tests.map do |test|
      k = -1
      @runs_prod.map do |run|
        k += 1
        if @j["#{test}-#{field}"][run]
          v = @j["#{test}-#{field}"][run]

          if (rt = hist["#{test}-#{field}"]) && rt[run]
            diff = v - rt[run]
            v = (diff / rt[run].to_f) * 100
          else
            v = 100
          end

          sums[k] += v

          v.round(1)
        else
          nil
        end
      end
    end
    desc = <<-DESC
    Runtime diff with previous run, from #{hist['date']}.
    DESC
    if @j['changes']
      desc += <<-DESC
        <br><br><strong>Changes: </strong>
        <p>
        #{@j['changes'].split("\n").join("<br>")}
        </p>
      DESC
    end
    sums.map! do |v|
      (v / @tests.size).round(1)
    end
    summary = {desc: 'Average, %', data: sums }
    {map: m, up_header: @runs_prod, left_header: @tests, summary: summary, lang: :up, description: desc, first_row: "Test"}
  end

  def to_h
    {
      "date": @j['date'],
      'arch': @j['arch'],
      'pc': @j['pc'],

      'langs_count': @langs.size,
      'runs_prod_count': @runs_prod.size,
      'tests_count': @j['tests'].size,
      'langs': all_langs,

      'runtime_table': runtime_table,
      'runtime_table_by_lang': runtime_table_by_best_run,

      'runtime_table_rel': runtime_table_rel,
      'runtime_table_by_lang_rel': runtime_table_by_best_run_rel,

      'memory_table': memory_table,      
      'memory_table_by_lang': memory_table_by_best_run,

      'source': source,
      'versions': versions,
      'compile': compile,
      'compile_by_lang': compile_by_lang,

      'hacking': hacking,
      'hacking_mem': hacking('mem-mb'),
      'hacking_data_runtime': hacking_data('runtime'),
      'hacking_data_rtscore': hacking_data_rtscore,
      'hacking_data_memory': hacking_data('mem-mb'),
      'history': history,
      'history_full': history(@runs_all),
      'prev_diff': prev_diff,

      'lang_rank': lang_rank,
      # 'awards': awards,
      'main_legend': main_legend,
    }
  end

  def _lang_for(run)
    v = run.downcase.split('/').first
    v = v.gsub("nim++", "nim").gsub("++", "pp").gsub("#", "sharp").gsub("js", "javascript")
    v = "golang" if v == "go"
    v
  end

  def _to_lang(run)
    v = run.downcase.split('/').first
    v = v.gsub("pp", "++").gsub("sharp", "#").gsub("golang", "go")
    v.capitalize
  end

  def _best_lang_run(runs = @runs_prod)
    h = Hash.new(0.0)
    runs.each do |run|
      @tests.each do |test|
        h[run] += @j["#{test}-runtime"][run]
      end
    end

    h2 = {}
    _langs = h.keys.map { |k| _lang_for(k) }.uniq.sort
    _langs.each do |lang|
      keys = h.keys.select { |k| _lang_for(k) == lang }

      min_runtime = 100000000.0
      min_runtime_key = ""
      keys.each do |k|
        if h[k] < min_runtime
          min_runtime = h[k]
          min_runtime_key = k
        end
      end
      h2[lang] = min_runtime_key
    end
    h2
  end

  def _star_str(n, all = 5)
    res = ""
    n.times { res += "★" }
    (all-n).times { res += "☆" }
    res
  end

  def small_data
    h = Hash.new
    @runs_all.each do |run|
      runtime = 0
      memory = 0
      perf = 0
      @tests.each do |test|
        runtime += @j["#{test}-runtime"][run]
        memory += @j["#{test}-mem-mb"][run]
        perf += performance(test, @j["#{test}-runtime"][run])
      end
      memory /= @tests.size
      perf /= @tests.size

      cpl = []

      unless @j["build-cmd"][run] == "true"
        cpl << format_float(@j['compile-time-cold'][run])
        cpl << format_float(@j['compile-usertime-cold'][run])
        cpl << format_float(@j['compile-memory-cold'][run])

        cpl << format_float(@j['compile-time-incremental'][run])
        cpl << format_float(@j['compile-usertime-incremental'][run])
        cpl << format_float(@j['compile-memory-incremental'][run])
      end

      h[run] = {
        lang: _to_lang(run),
        group: @runs_prod.include?(run) ? "prod" : "hack",
        runtime: format_float(runtime),
        memory: format_float(memory),
        performance_points: format_float(perf),
        compile: cpl,
      }
    end

    desc = <<-DESC
    LangArena summary json

    lang: language
    group: "prod" - main table; "hack" - excluded from the main table because it is slow or uses hack/unsafe flags
    memory: averaged peak RSS in MB for the run
    runtime: total benchmark run time in seconds, aggregated over all benchmarks (excludes warmup)
    performance_points: normalized summary performance in points from 0 to 100 (tagged points: 0 - worst, 50 - average, 90 - avg of the group of fast langs, 100 - perfect)
    compile: [cold-walltime, cold-usertime, cold-memory, inc-walltime, inc-usertime, inc-memory]
      (cold/inc - fresh compile without cache vs. compile after a 1-file change
       walltime: compile waiting time in seconds
       usertime: compile work time in seconds
       memory: peak RSS of the compiler in MB
       empty array [] means no separate compile step: interpreter / JIT-only / no build phase)

    expressiveness: language expressiveness in percent, higher is better
      (interpreted as: how much more expressive a language is compared to an average language; negative = less expressive than average)
    DESC

    s = source
    exp = {}
    up_index = s[:up_header].index("Expressiveness vs Avg, %")
    s[:left_header].each_with_index do |lang, i|
      exp[lang] = s[:map][i][up_index]
    end

    {:desc => desc, :date => @j['date'], :runs => h, :expressiveness => exp}
  end

  def small_generate
    File.open("small_data.js", 'w') do |f|
      f.write(custom_json(small_data, 3))
    end
  end
end

g = Gen.new(J)
g.check_missing
g.small_generate
g.generate
