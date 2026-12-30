def tirar_media(a, b)
    (a + b) / 2.0
end

def calculando_conceito(media)
    case media
    when 9..10 then "A"
    when 7..9 then "B"
    when 5..7 then "C"
    when 3..5 then "D"
    when 1..3 then "E"
    else "F"
    end  
end

def notaForaDoLimite?(nota)
    (nota < 0) or (nota > 10)   
end

puts "Seja bem-vindo ao Processador de Notas"
puts "Me diga qual arquivo está com as notas do seus alunos:"
arquivo_notas = gets.chomp

if not File.exist?(arquivo_notas)
    puts "ERRO | O arquivo '#{arquivo_notas}' não existe. Encerrando programa..."
else
    puts "Peguei o seu arquivo."
    puts "Qual é a nota mínima para aprovação?"
    nota_minima = Float(gets.chomp)

    if notaForaDoLimite?(nota_minima)
        puts "ERRO | Nota mínima maior que 10 ou menor que 0. Encerrando programa..."
        return  
    end
    
    # inicializando variáveis
    alunos = []
    lista_erros = []
    registros_lidos = 0
    validos = 0
    ignorados_erros = 0

    # lendo o arquivo
    File.foreach(arquivo_notas) do |line|
        
        registros_lidos += 1
        array_data = line.chomp.split(",")

        # verificação de formato
        begin
            nota1 = Float(array_data[2])
            nota2 = Float(array_data[3])
        rescue ArgumentError
            ignorados_erros += 1
            lista_erros.append({
                linha: registros_lidos,
                motivo: "ArgumentError / formato inválido",
                conteudo: line.chomp
            })
            next
        rescue TypeError
            ignorados_erros += 1
            lista_erros.append({
                linha: registros_lidos,
                motivo: "TypeError / formato inválido",
                conteudo: line.chomp
            })
            next
        end 

        if (notaForaDoLimite?(nota1) or notaForaDoLimite?(nota2))
            ignorados_erros += 1
            lista_erros.append({
                linha: registros_lidos,
                motivo: "AboveLimit / nota maior que 10 ou menor que 0",
                conteudo: line.chomp
            })
            next
        end

        nome = array_data[0]
        turma = array_data[1]

        validos += 1
        hash_info = {nome: nome, turma: turma, nota1: nota1, nota2: nota2}
        alunos.append(hash_info)
    end

    # calculando a media e o conceito
    alunos.each do |aluno|
        media = tirar_media(aluno[:nota1], aluno[:nota2])
        conceito = calculando_conceito(media)
        aluno[:media] = media
        aluno[:conceito] = conceito
        aluno[:status] = (media >= nota_minima)? "Aprovado" : "Reprovado"
    end

    alunos_por_turma = alunos.group_by {|a| a[:turma]}
                        .sort
                        .to_h
                        .transform_values{ |lista| lista.sort_by {|p| p[:nome].downcase}}

    # escrevendo o relatório final
    begin
        
        File.open("relatorio-final.txt", "w") do |relatorio|
            relatorio.puts "========================================"
            relatorio.puts "BOLETIM DE TURMAS - RELATÓRIO RESUMIDO"
            relatorio.puts "========================================"
            relatorio.puts "Arquivo de origem: #{arquivo_notas}"
            relatorio.puts "Política: aprovação >= #{nota_minima} | bônus +0.5 (máx. 10.0)"
            relatorio.puts "\nRESUMO GERAL"
            relatorio.puts "- Registros lidos: #{registros_lidos}"
        relatorio.puts "- Válidos processados: #{validos}"

        # print dos ignorados
        frase_ignorados = "- Ignorados / erros: #{ignorados_erros}" + ((ignorados_erros > 0)? " (ver seção de ocorrências)" : "")
        relatorio.puts frase_ignorados
        relatorio.puts "- Contagem por conceito: #{alunos.map{|a| a[:conceito]}.tally}"
        relatorio.puts
        
        # boletim de cada turma
        alunos_por_turma.each do |chave, lista|
            hash_aprovados_com_bonus = {}
            relatorio.puts "TURMA #{chave}"
            lista.each_with_index do |aluno, i|
                hash_aprovados_com_bonus.store(aluno[:nome], aluno[:media])
                relatorio.puts "#{i + 1}. #{aluno[:nome]} | Média: #{aluno[:media]} | Conceito: #{aluno[:conceito]} | Status: #{aluno[:status]}"  
            end
            relatorio.puts "- Média ajustada (aprovados): #{
                hash_aprovados_com_bonus
                .select{|_aluno, media| media >= 7}
                .transform_values{|media| [media + 0.5, 10.0].min}
                .transform_keys(&:to_s)
                }"
                relatorio.puts
            end
            
            # print dos ignorados/erros
            if ignorados_erros > 0
                relatorio.puts "OCORRÊNCIAS / ERROS"
                
                lista_erros.each do |erro|
                    relatorio.puts "- Linha #{erro[:linha]}: #{erro[:motivo]} (#{erro[:conteudo]})"
                end 
            end
            
        end
    rescue Errno::EACESS, Errno::ENOENT, Errno::EISDIR, Errno::ENOSPC, Errno::EDQUOT, IOError
        puts "Erro ao escrever o relatório final. Encerrando programa..."
    ensure puts "Encerrando programa..."
    end

end